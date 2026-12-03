#' Victims of selected offences by state and territory
#'
#' Annual numbers of recorded crime victims by state or territory and selected
#' offence, for calendar years 1993 to 2025. Victimisation rates are included
#' where published in Table 10 of the ABS publication *Recorded Crime -
#' Victims, 2025*.
#'
#' @format An [abs_table] (a tibble) with 4,224 rows and 7 columns:
#' \describe{
#'   \item{year}{Integer calendar year.}
#'   \item{state}{State or territory name.}
#'   \item{division}{Two-digit ANZSOC 2023 division code containing the
#'     selected offence category. Several categories share a code.}
#'   \item{offence}{Selected offence category label from the ABS table.}
#'   \item{subdivision}{Offence breakdown within `offence`, where supplied;
#'     `NA` for offence totals.}
#'   \item{number}{Number of victims from Table 9; `NA` where not published or
#'     not applicable.}
#'   \item{rate}{Victims per 100,000 persons in the state or territory from
#'     Table 10; `NA` where the rate is not published or the offence is not
#'     covered by Table 10.}
#' }
#' @details
#' Table 10 supplies rates for homicide (including its murder, attempted
#' murder and manslaughter breakdowns), assault, sexual assault and
#' kidnapping/abduction. Other Table 9 offence categories have no rate in
#' this dataset. Rates are published to one decimal place. The ABS randomly
#' adjusts cells to protect confidentiality, so components may not sum to
#' offence totals. The ABS offence labels are matched to their containing
#' ANZSOC 2023 division; for example, both robbery and blackmail/other
#' extortion have code `05`. Footnotes from both source tables are stored with the
#' data, together with the rows and columns each applies to: see
#' `show_notes(victims_state)`. Shared notes use their Table 9 marker; a
#' rate-only note uses an id prefixed with `rate-`. Table 9 footnote (r) has no
#' visible marker in the workbook and is attached to Victoria's burglary rows
#' based on its text. Table 10 places a Victoria extraction note on the Assault
#' row although its text mentions sexual assault; its source location is
#' retained. Consult the notes when comparing years or jurisdictions.
#'
#' @seealso [show_notes()] for the footnotes, and [abs_table] for the class.
#'
#' @source Australian Bureau of Statistics, *Recorded Crime - Victims, 2025*,
#'   Tables 9 and 10 (data cube "2. Victims of crime, states and territories").
#'   <https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-victims/2025>
#'
#' @examples
#' victims_state
#' show_notes(victims_state)
#' @examplesIf requireNamespace("dplyr", quietly = TRUE)
#' library(dplyr, warn.conflicts = FALSE)
#' # Victorian totals by offence in 2025
#' victims_state |>
#'   filter(year == 2025, state == "Victoria", is.na(subdivision))
#' @examplesIf requireNamespace("dplyr", quietly = TRUE) && requireNamespace("ggplot2", quietly = TRUE)
#' library(ggplot2)
#' # Sexual assault victimisation rates by state and territory
#' victims_state |>
#'   filter(offence == "Sexual assault") |>
#'   ggplot(aes(year, rate, colour = state)) +
#'   geom_line() +
#'   labs(
#'     x = "Calendar year",
#'     y = "Victims per 100,000",
#'     colour = NULL
#'   )
"victims_state"
