# Offenders by principal offence, sex and state

Annual counts and rates of offenders proceeded against by police, by
state or territory, principal offence and sex, for the financial years
2008-09 to 2024-25. From Tables 7-14 of the ABS publication *Recorded
Crime - Offenders, 2024-25* (one table per state or territory).

## Usage

``` r
offenders
```

## Format

An [abs_table](https://numbats.github.io/ozcrime/reference/abs_table.md)
(a tibble) with 6,732 rows and 7 columns:

- year:

  Integer giving the first calendar year of the financial year (1 July
  to 30 June), e.g. `2008` for 2008-09.

- state:

  Factor giving the state or territory, in the standard ABS order (New
  South Wales to Australian Capital Territory).

- sex:

  Factor with levels `Males`, `Females` and `Persons`. `Persons`
  includes offenders with an unknown sex.

- division:

  Two-digit ANZSOC division code of the principal offence. `NA` for
  `"Fare evasion"` and `"Total"`.

- offence:

  Principal offence (ANZSOC division name, possibly abbreviated),
  `"Fare evasion"` or `"Total"`.

- number:

  Number of offenders. `NA` where not published.

- rate:

  Offenders per 100,000 persons aged 10 years and over of the given sex
  in the state. `NA` where not published.

## Source

Australian Bureau of Statistics, *Recorded Crime - Offenders, 2024-25*,
Tables 7-14 (data cube "2. Offenders, states and territories").
<https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-offenders/2024-25>

## Details

An offender is counted once per year in each state, against their most
serious (principal) offence, however many offences they were proceeded
against for in that year.

Fare evasion is shown separately only for New South Wales, Victoria,
Queensland and South Australia, and is not published for some years. The
total includes it.

Australian figures (ABS Table 2) are the sums of the counts over states,
apart from small differences because the ABS randomly adjusts cells to
protect confidentiality. Rates cannot be summed over states.

The footnotes of the source tables are stored with the data, together
with the rows and columns each applies to: see `show_notes(offenders)`.
Notes that apply to one state only have ids starting with the state's
abbreviation, e.g. `"Vic-d"` for footnote (d) of the Victorian table, or
just `"Tas"` for an unlettered Tasmanian note. Use
`print(offenders, show_notes = TRUE)` to see the markers in the data.
Several record breaks in series for individual states.

## See also

[`show_notes()`](https://numbats.github.io/ozcrime/reference/show_notes.md)
for the footnotes, and
[abs_table](https://numbats.github.io/ozcrime/reference/abs_table.md)
for the class.

Other offenders datasets:
[`offenders_age`](https://numbats.github.io/ozcrime/reference/offenders_age.md),
[`offenders_age_offence`](https://numbats.github.io/ozcrime/reference/offenders_age_offence.md)

## Examples

``` r
offenders
#> Tables 7-14 Offenders, Principal offence by sex, states and territories, 2008–09 to 2024–25
#> # A tibble: 6,732 × 7
#>     year state           sex   division offence                     number  rate
#>    <int> <fct>           <fct> <chr>    <chr>                        <int> <dbl>
#>  1  2008 New South Wales Males 01       Homicide and related offen…    247   8.2
#>  2  2009 New South Wales Males 01       Homicide and related offen…    285   9.3
#>  3  2010 New South Wales Males 01       Homicide and related offen…    268   8.7
#>  4  2011 New South Wales Males 01       Homicide and related offen…    220   7  
#>  5  2012 New South Wales Males 01       Homicide and related offen…    223   7  
#>  6  2013 New South Wales Males 01       Homicide and related offen…    200   6.2
#>  7  2014 New South Wales Males 01       Homicide and related offen…    201   6.2
#>  8  2015 New South Wales Males 01       Homicide and related offen…    202   6.1
#>  9  2016 New South Wales Males 01       Homicide and related offen…    209   6.2
#> 10  2017 New South Wales Males 01       Homicide and related offen…    197   5.8
#> # ℹ 6,722 more rows
show_notes(offenders)
#> # A tibble: 43 × 5
#>    id    text                                                 scope row   column
#>    <chr> <chr>                                                <chr> <chr> <chr> 
#>  1 NA    Cells in this table have been randomly adjusted to … table  NA   NA    
#>  2 b     Rate per 100,000 persons aged 10 years and over for… colu…  NA   rate  
#>  3 c     Excludes ANZSOC division 14, subdivision 041 and gr… colu…  NA   offen…
#>  4 d     Principal offence division names may have been abbr… colu…  NA   offen…
#>  5 f     Excludes 041 dangerous or negligent operation of a … row   "off… NA    
#>  6 h     Excludes 1523 breach of bail.                        row   "off… NA    
#>  7 j     Includes offenders with an unknown sex.              row   "sex… NA    
#>  8 NSW   np = not published                                   row   "sta… NA    
#>  9 NSW-a 2024–25 data by sex in New South Wales may not be c… row   "sta… NA    
#> 10 NSW-e For New South Wales, division 02 may be overstated … row   "sta… NA    
#> # ℹ 33 more rows
library(dplyr, warn.conflicts = FALSE)
# Australian totals
offenders |>
  filter(sex == "Persons", offence == "Total") |>
  summarise(number = sum(number), .by = year)
#> # A tibble: 17 × 2
#>     year number
#>    <int>  <int>
#>  1  2008 375585
#>  2  2009 393267
#>  3  2010 387831
#>  4  2011 382097
#>  5  2012 397663
#>  6  2013 409892
#>  7  2014 413774
#>  8  2015 418349
#>  9  2016 413895
#> 10  2017 406760
#> 11  2018 394627
#> 12  2019 374638
#> 13  2020 359974
#> 14  2021 369488
#> 15  2022 347743
#> 16  2023 340674
#> 17  2024 344616
library(ggplot2)
# Offending rates by state (log scale)
offenders |>
  filter(sex == "Persons", offence == "Total") |>
  ggplot(aes(year, rate, colour = state)) +
  geom_line() +
  scale_y_log10() +
  labs(
    x = "Financial year (starting)",
    y = "Offenders per 100,000 (log scale)",
    colour = NULL
  )
```
