# Offenders by principal offence and age, Australia

Annual counts and rates of offenders proceeded against by police in
Australia, by principal offence and age group, for the financial years
2023-24 and 2024-25. From Tables 3 (counts) and 4 (rates) of the ABS
publication *Recorded Crime - Offenders, 2024-25*.

## Usage

``` r
offenders_age_offence
```

## Format

An [abs_table](https://numbats.github.io/ozcrime/reference/abs_table.md)
(a tibble) with 448 rows and 6 columns:

- year:

  Integer giving the first calendar year of the financial year (1 July
  to 30 June), e.g. `2023` for 2023-24.

- age:

  Factor giving the age group in years, with the same levels as in
  [offenders_age](https://numbats.github.io/ozcrime/reference/offenders_age.md).
  `"Total"` includes offenders with an unknown age.

- division:

  Two-digit ANZSOC division code of the principal offence. `NA` for the
  total.

- offence:

  Principal offence (ANZSOC division name, possibly abbreviated), or
  `"Total"`.

- number:

  Number of offenders.

- rate:

  Offenders per 100,000 persons in the age group.

## Source

Australian Bureau of Statistics, *Recorded Crime - Offenders, 2024-25*,
Tables 3 and 4 (data cube "1. Offenders, Australia").
<https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-offenders/2024-25>

## Details

An offender is counted once per year, against their most serious
(principal) offence, however many offences they were proceeded against
for in that year.

The source tables also have subtotals for ages 10-17 and 18 and over,
and the mean and median age for each offence. They are omitted here; the
subtotals are sums of the age groups.

Rows with `offence == "Total"` match the `Persons` rows of
[offenders_age](https://numbats.github.io/ozcrime/reference/offenders_age.md)
for the same years.

The footnotes of the source tables are stored with the data, together
with the rows and columns each applies to: see
`show_notes(offenders_age_offence)`.

## See also

[`show_notes()`](https://numbats.github.io/ozcrime/reference/show_notes.md)
for the footnotes, and
[abs_table](https://numbats.github.io/ozcrime/reference/abs_table.md)
for the class.

Other offenders datasets:
[`offenders`](https://numbats.github.io/ozcrime/reference/offenders.md),
[`offenders_age`](https://numbats.github.io/ozcrime/reference/offenders_age.md)

## Examples

``` r
offenders_age_offence
#> Tables 3-4 Offenders and offender rate, Principal offence by age, 2023–24 to 2024–25
#> # A tibble: 448 × 6
#>     year age   division offence                             number  rate
#>    <int> <fct> <chr>    <chr>                                <int> <dbl>
#>  1  2023 10-14 01       Homicide and related offences           12   0.7
#>  2  2024 10-14 01       Homicide and related offences            9   0.5
#>  3  2023 10-14 02       Acts intended to cause injury         4925 296. 
#>  4  2024 10-14 02       Acts intended to cause injury         4419 263. 
#>  5  2023 10-14 03       Sexual assault and related offences    663  39.8
#>  6  2024 10-14 03       Sexual assault and related offences    548  32.7
#>  7  2023 10-14 04       Dangerous/negligent acts                84   5  
#>  8  2024 10-14 04       Dangerous/negligent acts               104   6.2
#>  9  2023 10-14 05       Abduction/harassment                   220  13.2
#> 10  2024 10-14 05       Abduction/harassment                   201  12  
#> # ℹ 438 more rows
show_notes(offenders_age_offence)
#> # A tibble: 9 × 5
#>   id    text                                                  scope row   column
#>   <chr> <chr>                                                 <chr> <chr> <chr> 
#> 1 NA    Cells in this table have been randomly adjusted to a… table  NA   NA    
#> 2 a     Excludes ANZSOC division 14, subdivision 041 and gro… colu…  NA   offen…
#> 3 b     Principal offence division names may have been abbre… colu…  NA   offen…
#> 4 c     Includes offenders with an unknown age.               row   "age… NA    
#> 5 d     Excludes 041 dangerous or negligent operation of a v… row   "off… NA    
#> 6 e     Fare evasion excluded from theft but included in tot… row   "off… NA    
#> 7 f     Excludes 1523 breach of bail.                         row   "off… NA    
#> 8 g     Includes offenders with an unknown principal offence… row   "off… NA    
#> 9 NA    Rate per 100,000 persons aged 10 years and over for … colu…  NA   rate  
library(dplyr, warn.conflicts = FALSE)
offenders_age_offence |>
  filter(year == 2024, offence == "Theft")
#> Tables 3-4 Offenders and offender rate, Principal offence by age, 2023–24 to 2024–25
#> # A tibble: 14 × 6
#>     year age   division offence number  rate
#>    <int> <fct> <chr>    <chr>    <int> <dbl>
#>  1  2024 10-14 08       Theft     2358 140. 
#>  2  2024 15-17 08       Theft     3517 349  
#>  3  2024 18-19 08       Theft     1601 238. 
#>  4  2024 20-24 08       Theft     3588 200. 
#>  5  2024 25-29 08       Theft     3972 198. 
#>  6  2024 30-34 08       Theft     4511 220  
#>  7  2024 35-39 08       Theft     4361 218. 
#>  8  2024 40-44 08       Theft     3927 209. 
#>  9  2024 45-49 08       Theft     2773 169. 
#> 10  2024 50-54 08       Theft     2041 121. 
#> 11  2024 55-59 08       Theft     1113  72.1
#> 12  2024 60-64 08       Theft      695  45.3
#> 13  2024 65+   08       Theft      805  16.9
#> 14  2024 Total 08       Theft    35266 145. 
library(ggplot2)
# Age profile of offending rates for each offence, 2024-25
offenders_age_offence |>
  filter(year == 2024, age != "Total") |>
  ggplot(aes(age, rate, group = offence)) +
  geom_line() +
  facet_wrap(~offence, scales = "free_y", labeller = label_wrap_gen(25)) +
  labs(x = "Age group", y = "Offenders per 100,000") +
  theme(
    axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1),
    strip.text = element_text(size = 7)
  )
```
