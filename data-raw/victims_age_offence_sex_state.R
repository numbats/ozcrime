# Tidy Table 11:  Victims, Age at report by selected offences and sex, States and territories, 2025
# From workbook: "2. Victims of crime, states and territories (Tables 9 to 16)
#
# Needs `victims` list created by readabs.R; this script is sourced
# (downloading data) only if `victims` isn't already in the session.

if (!exists("victims")) {
  # this creates `victims`
  source(here::here("data-raw", "readabs.R"))
}

library(dplyr)
library(tidyr)
library(stringr)
library(vctrs)
library(glue)

oz_state_names <- c(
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

# "Under 18 years" -> "0-17", "18–34 years" -> "18-34",
# "55 years and over" -> "55+". Homicide, kidnapping/abduction and
# blackmail/other extortion have coarser age groups than the other offences,
# and every offence also has the subtotals 0-17 and 18+.
relabel_age <- function(x) {
  x <- str_replace(x, " years and over$", "+")
  x <- str_remove(x, " years$")
  x <- str_replace(x, "^Under 18$", "0-17")
  str_replace_all(x, "–", "-")
}


age_levels <- c(
  "0-9",
  "0-17",
  "10-17",
  "18-24",
  "18-34",
  "18+",
  "25-34",
  "35-44",
  "35-54",
  "45-54",
  "55-64",
  "55+",
  "65+",
  "Total"
)

# Rows 1-2 are the measure (Number / Victimisation rate) and state headers.
# Each offence block starts with a row holding only the offence in x2, and
# each sex block with a row holding only the sex in x1; the other rows are age
# groups. "np" (not published) becomes NA.
rectangle_victims_age <- function(raw) {
  sex_labels <- c("Males", "Females", "Persons")

  states <- c(
    NSW = "New South Wales",
    Vic. = "Victoria",
    Qld = "Queensland",
    SA = "South Australia",
    WA = "Western Australia",
    Tas. = "Tasmania",
    NT = "Northern Territory",
    ACT = "Australian Capital Territory"
  )

  first_row <- raw[1, -1] |> unlist() |> vec_fill_missing()
  first_row_type <- if_else(
    condition = str_starts(first_row, "Number"),
    true = "number",
    false = "rate"
  )

  victims_state_names <- states[unlist(raw[2, -1])]

  names(raw) <- c(
    "label",
    glue("{first_row_type}_{victims_state_names}")
  )

  body <- raw |>
    # drop two first rows
    slice_tail(n = -2L) |>
    mutate(
      is_offence = is.na(label),
      is_sex = label %in% sex_labels,
      offence = if_else(is_offence, `number_New South Wales`, NA),
      sex = if_else(is_sex, label, NA)
    ) |>
    fill(offence, sex) |>
    filter(!is_offence, !is_sex) |>
    select(
      -is_offence,
      -is_sex
    ) |>
    pivot_longer(
      cols = -c(offence, sex, label),
      names_to = c(".value", "state"),
      names_sep = "_"
    ) |>
    mutate(
      year = 2025L,
      state = factor(state, levels = states),
      sex = factor(sex, levels = sex_labels),
      age = factor(relabel_age(label), levels = age_levels),
      number = as.integer(na_if(number, "np")),
      rate = round(as.numeric(na_if(rate, "np")), 1)
    ) |>
    relocate(
      year,
      state,
      offence,
      sex,
      age,
      label,
      number,
      rate
    ) |>
    filter_out(
      when_any(
        # homicide, remove: 18+
        offence == "Homicide" & age == "18+",
        # assault, remove: under 18, 18+
        offence == "Assault" & age == "18+",
        offence == "Assault" & age == "0-17",
        # sexual assault, remove: Under 18, 18+
        offence == "Sexual assault" & age == "0-17",
        offence == "Sexual assault" & age == "18+",
        # kidnapping, KEEP: under 18, remove: 18+
        offence == "Kidnapping/abduction" & age == "18+",
        # Robbery, remove: under 18, 18+
        offence == "Robbery" & age == "0-17",
        offence == "Robbery" & age == "18+",
        # blackmail, remove: 18+
        offence == "Blackmail/other extortion" & age == "18+"
      )
    )
}

# Note locations in the raw table are the "Victimisation rate" header, the NSW
# headers ("Number / NSW"), the "Total" age row, and offence and sex block
# labels ("Homicide", "Persons"). Translate them to tidy columns and rows.
tidy_victims_age_notes <- function(notes) {
  states <- c(
    NSW = "New South Wales",
    Vic. = "Victoria",
    Qld = "Queensland",
    SA = "South Australia",
    WA = "Western Australia",
    Tas. = "Tasmania",
    NT = "Northern Territory",
    ACT = "Australian Capital Territory"
  )

  notes |>
    mutate(
      state = states[str_remove(column, "^.* / ")],
      row = case_when(
        !is.na(state) ~ sprintf('state == "%s"', state),
        scope == "row" ~ sprintf('age == "%s"', relabel_age(row)),
        row %in% sex_labels ~ sprintf('sex == "%s"', row),
        scope == "block" ~ sprintf('offence == "%s"', row)
      ),
      column = case_when(
        str_starts(column, "Number") ~ "number",
        str_starts(column, "Victimisation rate") ~ "rate"
      ),
      scope = case_when(
        !is.na(row) & !is.na(column) ~ "cell",
        !is.na(row) ~ "row",
        !is.na(column) ~ "column",
        .default = "table"
      )
    ) |>
    select(id, text, scope, row, column)
}

table_11 <- victims$`Table 11`

victims_table_11 <- rectangle_victims_age(table_11)

## need to get rid of the overlapping categories
unique(victims_table_11$offence)
levels(victims_table_11$age)

victims_age_offence_sex_state <- abs_table(
  tidy_victims_table_11,
  title = table_11@title,
  source = table_11@source,
  notes = tidy_victims_age_notes(table_11@notes)
)

stopifnot(
  !anyNA(victims_age_offence_sex_state$division_2023),
  !anyDuplicated(select(
    victims_age_offence_sex_state,
    state,
    offence,
    sex,
    age
  ))
)

## need to add ANZSOC codes later - here is some code on this

# ANZSOC 2023 division of each offence.
# These names don't quite match division names in anzsoc_codes_2023
# The link comes from "Data collection Scope" in the ABS methodology:
# https://www.abs.gov.au/methodologies/recorded-crime-victims-methodology/2025
# Robbery (subdivision 051) and blackmail/other extortion (052) share division
# 05
# sexual assault is subdivisions 031 and 032
# kidnapping/abduction is 042,
# homicide excludes driving causing death (0132).
# These are 2023 codes:
# the `division` column of `offenders` uses ANZSOC 2011.

# These are to match ones from mine were:
offence_division_2023 <- c(
  "homicide" = "01",
  "murder" = "01",
  "manslaughter" = "01",
  "attempted murder" = "01",
  "assault" = "02",
  "sexual assault" = "03",
  # "sexual assault" = c("031", "032"),
  "kidnapping/abduction" = "042",
  "robbery" = "051",
  "unarmed robbery" = "051",
  "armed robbery" = "051",
  "blackmail/other extortion" = "052",
  "burglary" = "06",
  # "motor vehicle theft" = c("0711", "0712"),
  "motor vehicle theft" = "071",
  "other theft" = c("0713", "0720", "0730", "0792", "0799")
)
## anszoc codes do not match?
unique(victims_table_11$offence)
anzsoc_codes_2023
victims_anszoc <- victims_table_11 |>
  left_join(offence_division_2023, by = "offence") |>
  relocate(division_2023, .before = offence)
