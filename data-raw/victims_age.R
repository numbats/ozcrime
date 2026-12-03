# Tidy the victims Table 2 (workbook 1) read by readabs.R.

library(readxl)
library(dplyr)
library(stringr)


# Needs the `victims` list created by readabs.R; that script is sourced
# (downloading the data) only if `victims` isn't already in the session.

if (!exists("victims")) {
  source(here::here("data-raw", "readabs.R"))
}

# Tidying ---------------------------------------------------------------------

symbol_to_na <- function(x) {
  x[x %in% c("np", "na")] <- NA
  x
}

relabel_age <- function(x) {
  x <- gsub("[–—]", "-", x)                      # en/em dash -> hyphen
  x <- sub("^Under ([0-9]+) years?$", "0-17", x) # "Under 18 years" -> "<18"
  x <- sub(" years and over$", "+", x)           # "55 years and over" -> "55+"
  x <- sub(" and over$", "+", x)                 # "55 and over" -> "55+"
  x <- sub(" years?$", "", x)                    # "18-24 years" -> "18-24"
  x
}

tidy_victims_age <- function(raw, sex_labels = c("Males", "Females", "Persons")) {
  # Row 1: "Number" (col 2) and "Victimisation rate" (col 18), NA elsewhere
  # Row 2: "Sex and age at report", then the years for each measure
  measure <- vctrs::vec_fill_missing(unlist(raw[1, -1]))   # fills merged cells
  measure <- ifelse(grepl("^Number", measure), "number", "rate")
  year <- substr(unlist(raw[2, -1]), 1, 4)
  names(raw) <- c("label", paste(measure, year, sep = "_"))
  
  body <- raw[-(1:2), ]
  body$label <- stringr::str_squish(body$label)
  body <- body[rowSums(!is.na(body)) > 0, ]                # drop blank rows
  
  # offence rows: column 1 is NA, offence name sits in column 2
  is_offence <- is.na(body$label)
  body$offence <- ifelse(is_offence, body[[2]], NA)
  body <- tidyr::fill(body, offence)[!is_offence, ]
  
  # remove footnote markers such as "(h)" from offence names
  body$offence <- body$offence |>
    stringr::str_remove_all("\\s*\\([a-z]\\)") |>
    stringr::str_squish()
  
  # sex rows: label only, filled down within each offence
  is_sex <- body$label %in% sex_labels
  body$sex <- ifelse(is_sex, body$label, NA)
  body <- body |>
    dplyr::group_by(offence) |>
    tidyr::fill(sex) |>
    dplyr::ungroup()
  body <- body[!is_sex, ]
  
  # age rows
  body$age <- body$label |>
    gsub("[–—]", "-", x = _) |> # en/em dash -> hyphen
    trimws()
  body$label <- NULL
  
  # drop "18 years and over" everywhere
  body <- body[body$age != "18 years and over", ]
  
  # drop "Under 18 years" where 0-9 and 10-17 both exist for that offence + sex
  body <- body |>
    dplyr::group_by(offence, sex) |>
    dplyr::filter(!(age == "Under 18 years" &
                      all(c("0-9 years", "10-17 years") %in% age))) |>
    dplyr::ungroup()
  
  body$age <- relabel_age(body$age)
  body$age <- factor(body$age, levels = unique(body$age))   
  body$offence <- factor(body$offence, levels = unique(body$offence))
  
  body |>
    tidyr::pivot_longer(
      -c(offence, sex, age),
      names_to = c(".value", "year"),
      names_sep = "_"
    ) |>
    dplyr::mutate(
      year = as.integer(year),
      sex = factor(sex, levels = sex_labels),
      number = as.integer(symbol_to_na(number)),
      rate = round(as.numeric(symbol_to_na(rate)), 1)
    ) |>
    dplyr::select(year, sex, age, offence, number, rate)
}

victims_age <- tidy_victims_age(victims[["Table 2"]])

# Save victims_age
usethis::use_data(victims_age, overwrite = TRUE)