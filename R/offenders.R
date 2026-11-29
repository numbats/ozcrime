#' Offenders by principal offence, sex and state
#'
#' Annual counts and rates of offenders proceeded against by police, by
#' state or territory, principal offence and sex, for the financial years
#' 2008-09 to 2024-25. From Tables 7-14 of the ABS publication *Recorded
#' Crime - Offenders, 2024-25* (one table per state or territory).
#'
#' An offender is counted once per year in each state, against their most
#' serious (principal) offence, however many offences they were proceeded
#' against for in that year.
#'
#' @format An [abs_table] (a tibble) with 6,732 rows and 7 columns:
#' \describe{
#'   \item{year}{Integer giving the first calendar year of the financial
#'     year (1 July to 30 June), e.g. `2008` for 2008-09.}
#'   \item{state}{Factor giving the state or territory, in the standard ABS
#'     order (New South Wales to Australian Capital Territory).}
#'   \item{sex}{Factor with levels `Males`, `Females` and `Persons`.
#'     `Persons` includes offenders with an unknown sex.}
#'   \item{division}{Two-digit ANZSOC division code of the principal offence.
#'     `NA` for `"Fare evasion"` and `"Total"`.}
#'   \item{offence}{Principal offence (ANZSOC division name, possibly
#'     abbreviated), `"Fare evasion"` or `"Total"`.}
#'   \item{number}{Number of offenders. `NA` where not published.}
#'   \item{rate}{Offenders per 100,000 persons aged 10 years and over of the
#'     given sex in the state. `NA` where not published.}
#' }
#'
#' @details
#' Fare evasion is shown separately only for New South Wales, Victoria,
#' Queensland and South Australia, and is not published for some years.
#' The total includes it.
#'
#' Australian figures (ABS Table 2) are the sums of the counts over states,
#' apart from small differences because the ABS randomly adjusts cells to
#' protect confidentiality. Rates cannot be summed over states.
#'
#' The footnotes of the source tables are stored with the data, together
#' with the rows and columns each applies to: see `show_notes(offenders)`.
#' Notes that apply to one state only have ids starting with the state's
#' abbreviation, e.g. `"Vic-d"` for footnote (d) of the Victorian table, or
#' just `"Tas"` for an unlettered Tasmanian note. Use
#' `print(offenders, show_notes = TRUE)` to see the markers in the data.
#' Several record breaks in series for individual states.
#'
#' @seealso [show_notes()] for the footnotes, and [abs_table] for the class.
#' @family offenders datasets
#'
#' @source Australian Bureau of Statistics, *Recorded Crime - Offenders,
#'   2024-25*, Tables 7-14 (data cube "2. Offenders, states and
#'   territories").
#'   <https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-offenders/2024-25>
#'
#' @examples
#' offenders
#' show_notes(offenders)
#' @examplesIf requireNamespace("dplyr", quietly = TRUE)
#' library(dplyr, warn.conflicts = FALSE)
#' # Australian totals
#' offenders |>
#'   filter(sex == "Persons", offence == "Total") |>
#'   summarise(number = sum(number), .by = year)
#' @examplesIf requireNamespace("dplyr", quietly = TRUE) && requireNamespace("ggplot2", quietly = TRUE)
#' library(ggplot2)
#' # Offending rates by state (log scale)
#' offenders |>
#'   filter(sex == "Persons", offence == "Total") |>
#'   ggplot(aes(year, rate, colour = state)) +
#'   geom_line() +
#'   scale_y_log10() +
#'   labs(
#'     x = "Financial year (starting)",
#'     y = "Offenders per 100,000 (log scale)",
#'     colour = NULL
#'   )
"offenders"

#' Offenders by age and sex, Australia
#'
#' Annual counts and rates of offenders proceeded against by police in
#' Australia, by age group and sex, for the financial years 2008-09 to
#' 2024-25. From Table 5 of the ABS publication *Recorded Crime - Offenders,
#' 2024-25*.
#'
#' An offender is counted once per year, however many offences they were
#' proceeded against for in that year. Age is the offender's age when
#' proceeded against.
#'
#' @format An [abs_table] (a tibble) with 714 rows and 5 columns:
#' \describe{
#'   \item{year}{Integer giving the first calendar year of the financial
#'     year (1 July to 30 June), e.g. `2008` for 2008-09.}
#'   \item{sex}{Factor with levels `Males`, `Females` and `Persons`.
#'     `Persons` includes offenders with an unknown sex.}
#'   \item{age}{Factor giving the age group in years: `"10-14"`, `"15-17"`,
#'     `"18-19"`, then five-year groups to `"60-64"`, `"65+"` and `"Total"`.
#'     `"Total"` includes offenders with an unknown age, so it can exceed
#'     the sum of the groups.}
#'   \item{number}{Number of offenders.}
#'   \item{rate}{Offenders per 100,000 persons of the given sex and age
#'     group.}
#' }
#'
#' @details
#' The source table also has subtotals for ages 10-17 and 18 and over, and
#' the mean and median age. They are omitted here; the subtotals are sums of
#' the age groups.
#'
#' The footnotes of the source table are stored with the data, together with
#' the rows and columns each applies to: see `show_notes(offenders_age)`.
#'
#' @seealso [show_notes()] for the footnotes, and [abs_table] for the class.
#' @family offenders datasets
#'
#' @source Australian Bureau of Statistics, *Recorded Crime - Offenders,
#'   2024-25*, Table 5 (data cube "1. Offenders, Australia").
#'   <https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-offenders/2024-25>
#'
#' @examples
#' offenders_age
#' show_notes(offenders_age)
#' @examplesIf requireNamespace("dplyr", quietly = TRUE)
#' library(dplyr, warn.conflicts = FALSE)
#' offenders_age |>
#'   filter(sex == "Persons", year == 2024)
#' @examplesIf requireNamespace("dplyr", quietly = TRUE) && requireNamespace("ggplot2", quietly = TRUE)
#' library(ggplot2)
#' # Age profile of offending rates, by year
#' offenders_age |>
#'   filter(sex != "Persons", age != "Total") |>
#'   ggplot(aes(age, rate, group = year, colour = year)) +
#'   geom_line() +
#'   facet_wrap(~sex) +
#'   labs(x = "Age group", y = "Offenders per 100,000", colour = "Year") +
#'   theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))
"offenders_age"

#' Offenders by principal offence and age, Australia
#'
#' Annual counts and rates of offenders proceeded against by police in
#' Australia, by principal offence and age group, for the financial years
#' 2023-24 and 2024-25. From Tables 3 (counts) and 4 (rates) of the ABS
#' publication *Recorded Crime - Offenders, 2024-25*.
#'
#' An offender is counted once per year, against their most serious
#' (principal) offence, however many offences they were proceeded against
#' for in that year.
#'
#' @format An [abs_table] (a tibble) with 448 rows and 6 columns:
#' \describe{
#'   \item{year}{Integer giving the first calendar year of the financial
#'     year (1 July to 30 June), e.g. `2023` for 2023-24.}
#'   \item{age}{Factor giving the age group in years, with the same levels
#'     as in [offenders_age]. `"Total"` includes offenders with an unknown
#'     age.}
#'   \item{division}{Two-digit ANZSOC division code of the principal offence.
#'     `NA` for the total.}
#'   \item{offence}{Principal offence (ANZSOC division name, possibly
#'     abbreviated), or `"Total"`.}
#'   \item{number}{Number of offenders.}
#'   \item{rate}{Offenders per 100,000 persons in the age group.}
#' }
#'
#' @details
#' The source tables also have subtotals for ages 10-17 and 18 and over, and
#' the mean and median age for each offence. They are omitted here; the
#' subtotals are sums of the age groups.
#'
#' Rows with `offence == "Total"` match the `Persons` rows of
#' [offenders_age] for the same years.
#'
#' The footnotes of the source tables are stored with the data, together
#' with the rows and columns each applies to: see
#' `show_notes(offenders_age_offence)`.
#'
#' @seealso [show_notes()] for the footnotes, and [abs_table] for the class.
#' @family offenders datasets
#'
#' @source Australian Bureau of Statistics, *Recorded Crime - Offenders,
#'   2024-25*, Tables 3 and 4 (data cube "1. Offenders, Australia").
#'   <https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-offenders/2024-25>
#'
#' @examples
#' offenders_age_offence
#' show_notes(offenders_age_offence)
#' @examplesIf requireNamespace("dplyr", quietly = TRUE)
#' library(dplyr, warn.conflicts = FALSE)
#' offenders_age_offence |>
#'   filter(year == 2024, offence == "Theft")
#' @examplesIf requireNamespace("dplyr", quietly = TRUE) && requireNamespace("ggplot2", quietly = TRUE)
#' library(ggplot2)
#' # Age profile of offending rates for each offence, 2024-25
#' offenders_age_offence |>
#'   filter(year == 2024, age != "Total") |>
#'   ggplot(aes(age, rate, group = offence)) +
#'   geom_line() +
#'   facet_wrap(~offence, scales = "free_y", labeller = label_wrap_gen(25)) +
#'   labs(x = "Age group", y = "Offenders per 100,000") +
#'   theme(
#'     axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1),
#'     strip.text = element_text(size = 7)
#'   )
"offenders_age_offence"
