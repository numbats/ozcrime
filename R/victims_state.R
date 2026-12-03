#' Victims of selected offences by state and territory
#'
#' Annual numbers of recorded crime victims by state or territory and selected
#' offence, for calendar years 1993 to 2025. Victimisation rates are included
#' where published in Table 10 of the ABS publication *Recorded Crime -
#' Victims, 2025*.
#'
#' @format An [abs_table] (a tibble) with 4,224 rows and 6 columns:
#' \describe{
#'   \item{year}{Integer calendar year.}
#'   \item{state}{State or territory name.}
#'   \item{division}{Selected offence category from the ABS table.}
#'   \item{subdivision}{Offence breakdown within `division`, where supplied;
#'     `NA` for division totals.}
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
#' division totals. The source tables also contain footnotes on breaks in
#' series and differences in state reporting practices; consult them when
#' comparing years or jurisdictions. The table's title and source are stored
#' with the data; the footnotes are not included.
#'
#' @seealso [abs_table] for the class and its print method.
#'
#' @source Australian Bureau of Statistics, *Recorded Crime - Victims, 2025*,
#'   Tables 9 and 10 (data cube "2. Victims of crime, states and territories").
#'   <https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-victims/2025>
#'
#' @examples
#' victims_state
#' subset(victims_state, year == 2025 & state == "Victoria")
"victims_state"
