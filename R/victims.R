#' Victims by age at report, sex, selected offence and state
#'
#' Annual counts and rates of victims of selected offences recorded by
#' police, by state or territory, offence, sex and age at report, for the
#' calendar years 2018 to 2025. Each year comes from its own release of the
#' ABS publication *Recorded Crime - Victims*: Table 11 of the 2020 to 2025
#' releases, and Table 7 of the 2018 and 2019 releases.
#'
#' Offence and age labels are kept as the ABS published them, so they differ
#' between years (see Details).
#'
#' @format An [abs_table] (a tibble) with 9,360 rows and 7 columns:
#' \describe{
#'   \item{year}{Integer giving the calendar year.}
#'   \item{state}{Factor giving the state or territory, in the standard ABS
#'     order (New South Wales to Australian Capital Territory).}
#'   \item{offence}{Character giving the offence: homicide, assault, sexual
#'     assault, kidnapping/abduction, robbery and blackmail/extortion, as
#'     labelled in each year's table.}
#'   \item{sex}{Factor with levels `Males`, `Females` and `Persons`.
#'     `Persons` includes victims whose sex was not specified.}
#'   \item{age}{Character giving the age group at report, as labelled in
#'     each year's table, or `"Total"`, which includes victims whose age was
#'     not specified.}
#'   \item{number}{Number of victims. `NA` where not published.}
#'   \item{rate}{Victims per 100,000 persons of the given sex and age group
#'     in the state. `NA` where not published.}
#' }
#'
#' @details
#' The labels change between years:
#'
#' * Offences are in capitals in 2018. From 2025 the ABS uses the 2023
#'   ANZSOC names, so "Homicide and related offences" becomes "Homicide" and
#'   "Blackmail/extortion" becomes "Blackmail/other extortion". The homicide
#'   footnote gives the same definition in every year.
#' * From 2018 to 2020, homicide, kidnapping/abduction and
#'   blackmail/extortion have the age groups 0-19, 20-34, 35-54 and 55 years
#'   and over, and the other offences have 0-9, 10-14, 15-19, 20-24,
#'   ten-year groups to 55-64, and 65 years and over. From 2021 the first
#'   three have Under 18, 18-34, 35-54 and 55 years and over, and the others
#'   0-9, 10-17, 18-24, ten-year groups to 55-64, and 65 years and over.
#' * From 2021 every offence also has the subtotal "18 years and over", and
#'   the offences with 0-9 and 10-17 have the subtotal "Under 18 years", so
#'   summing all the age rows of a year counts some victims twice.
#' * Age labels use an en dash, as in `"18–24 years"`.
#'
#' The 2018 and 2019 tables are titled "Age by selected offences" rather
#' than "Age at report", have no footnotes, and leave suppressed cells empty
#' rather than marking them "np"; those cells are `NA` here.
#'
#' The footnotes of each year's table are stored with the data, and each
#' applies to that year's rows: see `show_notes(victims)`. Their ids start
#' with the year, e.g. `"2024-b"` for footnote (b) of the 2024 table, or just
#' `"2024"` for an unlettered note. The 2024 table uses the letter (e) for
#' two different footnotes, so `"2024-e"` appears twice.
#'
#' @seealso [show_notes()] for the footnotes, and [abs_table] for the class.
#' @family victims datasets
#'
#' @source Australian Bureau of Statistics, *Recorded Crime - Victims*,
#'   2018 to 2025 releases: Table 7 (2018 and 2019) or Table 11 (2020 to
#'   2025) of data cube 2, "Victims of crime, states and territories".
#'   <https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-victims>
#'
#' @examples
#' victims
#' show_notes(victims)
#' @examplesIf requireNamespace("dplyr", quietly = TRUE)
#' library(dplyr, warn.conflicts = FALSE)
#' # Victims of sexual assault by state, 2025
#' victims
#' victims |>
#'   filter(
#'     year == 2025,
#'     offence == "Sexual assault",
#'     sex == "Persons",
#'     age == "Total"
#'   )
#' @examplesIf requireNamespace("dplyr", quietly = TRUE) && requireNamespace("ggplot2", quietly = TRUE)
#' library(ggplot2)
#' # Robberies
#' victims_robbery <- victims |>
#'   filter(
#'   offence == "Robbery" | offence == "ROBBERY"
#'   ) |>
#'   filter(
#'     sex != "Persons",
#'     !age %in% c("Under 18 years", "18 years and over", "Total")
#'   )
#'   victims_robbery_2025 <- victims_robbery |>
#'   filter(
#'     year == 2025
#'   )
#'
#'   ggplot(victims_robbery_2025,
#'     aes(x = age, y = rate, colour = sex, group = sex)) +
#'   geom_line() +
#'   facet_wrap(~state) +
#'   labs(x = "Age at report", y = "Victims per 100,000", colour = NULL)
#'
#' # Victims over time. The "Total" age group collapses the age groups: it
#' # includes victims with an unknown age, and summing the age rows would
#' # count the "Under 18 years" and "18 years and over" subtotals twice.
#' # Offence names are in capitals in 2018 and two were renamed in 2025, so
#' # they are made consistent first.
#' victims |>
#'   filter(sex == "Persons", age == "Total") |>
#'   mutate(
#'     offence = tolower(offence),
#'     offence = case_when(
#'       offence == "homicide and related offences" ~ "homicide",
#'       offence == "blackmail/extortion" ~ "blackmail/other extortion",
#'       .default = offence
#'     )
#'   ) |>
#'   ggplot(aes(year, rate, colour = state)) +
#'   geom_line() +
#'   facet_wrap(~offence, scales = "free_y") +
#'   labs(x = "Year", y = "Victims per 100,000", colour = NULL)
"victims"
