#' Victims of crime by state and territory
#'
#' Eight tidy tables from the ABS *Recorded Crime - Victims, 2025* state and
#' territory data cube. Each list element is an [abs_table] with source title,
#' publication and footnotes. The list is named `"Table 9"` to `"Table 16"`.
#'
#' @format A named list of eight [abs_table] objects:
#' \describe{
#'   \item{Table 9}{Annual victim counts by offence, 1993–2025.}
#'   \item{Table 10}{Annual victimisation rates by selected offences, 1993–2025.}
#'   \item{Table 11}{Counts and rates by offence, sex and age at report, 2025.}
#'   \item{Table 12}{Counts and proportions by offence and location, 2025.}
#'   \item{Table 13}{Counts and proportions by offence and weapon, 2025.}
#'   \item{Table 14}{Counts and proportions by offence and investigation outcome, 2025.}
#'   \item{Table 15}{Counts and proportions of sexual assault victims by sex,
#'     reporting delay and year, 2014–2025.}
#'   \item{Table 16}{Sexual assault victim counts by sex and age at incident, 2025.}
#' }
#'
#' @details
#' Each observation is identified by its calendar year (where present), state, offence
#' (where present), and the table's other dimensions. Source subtotals and
#' detailed categories are both retained; do not sum them together. `number`
#' gives victim counts, `rate` victims per 100,000 people, and `proportion`
#' a percentage. `NA` represents source `np` (not published) or `na` (not
#' applicable); the meanings are retained in [show_notes()].
#'
#' Tables 9–14 include `anzsoc_code` from the bundled ANZSOC 2011 lookup.
#' Codes have two digits for a division and three for a subdivision. Source
#' categories finer than the lookup's subdivisions inherit their parent's
#' subdivision code. The source labels remain in the offence and detail
#' columns. `parent_age`, `parent_location`, `parent_weapon`,
#' `parent_outcome` and `parent_time_to_report` identify source subtotals.
#'
#' @seealso [show_notes()], [abs_table()], [anzsoc_codes_2011]
#' @source Australian Bureau of Statistics, *Recorded Crime - Victims, 2025*,
#'   Tables 9–16, data cube "Victims of crime, states and territories".
#'   <https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-victims/2025>
#' @examples
#' victims_states[["Table 9"]]
#' show_notes(victims_states[["Table 9"]])
"victims_states"
