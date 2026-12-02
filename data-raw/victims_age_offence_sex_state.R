# Tidy "Victims, Age at report by selected offences and sex, States and
# territories" from spreadsheet 2 of each Recorded Crime – Victims release.
# It is Table 11 from 2020. In 2018 and 2019 it is Table 7, titled "Victims,
# Age by selected offences and sex, States and territories".
#
# The spreadsheets are downloaded by data-raw/download_victims.R. Sourcing
# this script stacks every year into the `victims` dataset and saves it with
# usethis::use_data(). To look at one year:
#
#   read_victims_age(2018)       # the sheet as read, before tidying
#   tidy_victims_age(2018)       # one row per state, offence, sex and age
#   victims_age_footnotes(2018)  # the footnotes below the table
#
# Offence and age labels are kept as the ABS writes them, so they differ
# between years: the age groups change in 2021, the 2018 offences are in
# capitals, and the 2025 release renames two offences.

# The abs_table class is defined in the package
pkgload::load_all(here::here(), quiet = TRUE)

library(readxl)
library(readr)
library(dplyr)
library(tidyr)
library(stringr)
library(purrr)
library(fs)

victims_dir <- here::here("data-raw", "victims")

state_names <- c(
  NSW = "New South Wales",
  Vic. = "Victoria",
  Qld = "Queensland",
  SA = "South Australia",
  WA = "Western Australia",
  Tas. = "Tasmania",
  NT = "Northern Territory",
  ACT = "Australian Capital Territory"
)
sex_labels <- c("Males", "Females", "Persons")

# Find and read the table -----------------------------------------------------

# Spreadsheet 2 of a release, e.g. "2. Victims of crime, states and
# territories (Tables 9 to 16).xlsx". The leading "/" skips Excel's "~$2. ..."
# lock files.
victims_states_file <- function(year) {
  dir <- path(victims_dir, year)
  file <- if (dir_exists(dir)) dir_ls(dir, regexp = "/2\\. [^/]+\\.xlsx?$")
  if (length(file) != 1) {
    stop(
      "Expected one spreadsheet 2 in ",
      dir,
      ". Has data-raw/download_victims.R been run?"
    )
  }
  file
}

age_title <- regex(
  "^Table [0-9]+ Victims, Age (at report )?by selected offences and sex, States and territories",
  ignore_case = TRUE
)

# The sheet whose title (in its first few rows) matches `age_title`
victims_age_sheet <- function(file) {
  sheets <- str_subset(excel_sheets(file), "^Table")
  titles <- map_chr(sheets, \(sheet) {
    top <- read_excel(
      file,
      sheet,
      col_names = FALSE,
      col_types = "text",
      n_max = 6,
      .name_repair = "minimal"
    )
    str_subset(unlist(top), age_title)[1]
  })
  sheet <- sheets[!is.na(titles)]
  if (length(sheet) != 1) {
    stop("Expected one age table in ", file, ", found ", length(sheet))
  }
  sheet
}

# The sheet as text, with columns x1, x2, ... and the empty columns dropped
# (some sheets are formatted out to column XFD).
read_victims_age <- function(year) {
  file <- victims_states_file(year)
  read_excel(
    file,
    sheet = victims_age_sheet(file),
    col_names = FALSE,
    col_types = "text",
    .name_repair = \(x) paste0("x", seq_along(x))
  ) |>
    select(where(\(x) any(!is.na(x)))) |>
    rename_with(\(x) paste0("x", seq_along(x)))
}

# Layout of the sheet ---------------------------------------------------------

# Footnote markers are letters in brackets after a label, e.g. "Persons(e)"
# or "NSW(b)".
strip_markers <- function(x) {
  str_trim(str_remove_all(x, "\\([a-z]{1,2}\\)"))
}

# Rows of the sheet: the header row ("Sex and age ..."), which has the measure
# row (Number / Victimisation rate) above it; the last row of the body, which
# is the last row with values; and the copyright line below the footnotes.
table_rows <- function(raw) {
  header <- which(str_detect(raw$x1, "^Sex and age"))[1]
  stopifnot(!is.na(header))
  copyright <- c(which(str_detect(raw$x1, "^©")), nrow(raw) + 1)[1]
  has_values <- rowSums(!is.na(select(raw, -x1))) > 0
  last <- max(which(has_values & seq_len(nrow(raw)) < copyright))
  list(header = header, last = last, copyright = copyright)
}

# "np" (not published) becomes NA, as do the empty cells of the 2018 and 2019
# tables, which are suppressed values rather than zeros.
parse_value <- function(x) {
  parse_double(x, na = c("", "NA", "np", "na"))
}

# Tidy one year ---------------------------------------------------------------

# Each offence block starts with a row holding only the offence (in x2), and
# each sex block with a row holding only the sex (in x1). The other rows are
# age groups, with the numbers for each state and then the rates.
tidy_victims_age <- function(year) {
  raw <- read_victims_age(year)
  rows <- table_rows(raw)

  # The measure of each value column is above its state, in the first column
  # of its group only, so it is filled to the right.
  columns <- tibble(
    column = names(raw)[-1],
    measure = unlist(raw[rows$header - 1, -1]),
    state = unname(state_names[strip_markers(unlist(raw[rows$header, -1]))])
  ) |>
    fill(measure) |>
    mutate(
      measure = if_else(
        str_detect(measure, regex("^Number", ignore_case = TRUE)),
        "number",
        "rate"
      )
    )
  stopifnot(!anyNA(columns$state))

  raw |>
    slice((rows$header + 1):rows$last) |>
    mutate(
      x1 = strip_markers(x1),
      offence = if_else(is.na(x1) & !is.na(x2), strip_markers(x2), NA),
      sex = if_else(x1 %in% sex_labels, x1, NA)
    ) |>
    fill(offence, sex) |>
    filter(!is.na(x1), !x1 %in% sex_labels) |>
    rename(age = x1) |>
    pivot_longer(-c(offence, sex, age), names_to = "column") |>
    left_join(columns, by = "column") |>
    select(-column) |>
    pivot_wider(names_from = measure, values_from = value) |>
    mutate(
      year = as.integer(year),
      state = factor(state, levels = state_names),
      sex = factor(sex, levels = sex_labels),
      number = as.integer(round(parse_value(number))),
      rate = round(parse_value(rate), 1)
    ) |>
    select(year, state, offence, sex, age, number, rate)
}

read_victims_age(2025)

# The footnotes between the table and the copyright line, with their letter.
# Notes without a letter, such as "np = not published", have id NA. The 2018
# and 2019 tables have no footnotes.
victims_age_footnotes <- function(year) {
  raw <- read_victims_age(year)
  rows <- table_rows(raw)
  raw |>
    filter(
      row_number() > rows$last,
      row_number() < rows$copyright,
      !is.na(x1),
      x1 != "Footnotes"
    ) |>
    transmute(
      year = as.integer(year),
      id = str_match(x1, "^\\(([a-z]{1,2})\\)")[, 2],
      text = str_trim(str_remove(x1, "^\\([a-z]{1,2}\\)"))
    )
}

# All years -------------------------------------------------------------------

years <- 2018:2025

# Footnote letters mean different things in different years, so each note
# applies to its own year's rows, with the year in its id: "2024-b", or just
# "2024" for a note without a letter.
year_notes <- function(year) {
  victims_age_footnotes(year) |>
    transmute(
      id = if_else(is.na(id), as.character(year), paste0(year, "-", id)),
      text,
      scope = "row",
      row = paste("year ==", year),
      column = NA_character_
    )
}

relabel_age <- function(x) {
  x <- sub(" years and over$", "+", x)
  x <- sub(" and over$", "+", x)
  x <- sub(" years$", "", x)
  x <- sub("Under 18", "0-17", x)
  gsub("–", "-", x)
}

age_levels <- c(
  "0-9",
  "10-14",
  "15-19",
  "20-24",
  "25-34",
  "35-44",
  "45-54",
  "55-64",
  "0-19",
  "20-34",
  "35-54",
  "55+",
  "65+",
  "Total"
)

victims_age_offence_sex_state_raw <- map(years, tidy_victims_age) |>
  list_rbind() |>
  mutate(
    age = relabel_age(age),
    age = factor(age, ),
    offence = str_to_sentence(offence)
  )

unique(victims_age_offence_sex_state_raw$age) |> sort()

stopifnot(
  !anyDuplicated(select(victims_data_raw, year, state, offence, sex, age))
)


victims_age_offence_sex_state <- abs_table(
  victims_data,
  title = "Table 11, Victims, Age at report by selected offences and sex, States and territories, 2018–2025",
  source = "Recorded Crime – Victims, 2018 to 2025: Table 7 (2018 and 2019) and Table 11 (2020 to 2025) of spreadsheet 2",
  notes = map(years, year_notes) |> list_rbind()
)


usethis::use_data(victims, overwrite = TRUE)
