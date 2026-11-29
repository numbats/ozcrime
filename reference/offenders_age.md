# Offenders by age and sex, Australia

Annual counts and rates of offenders proceeded against by police in
Australia, by age group and sex, for the financial years 2008-09 to
2024-25. From Table 5 of the ABS publication *Recorded Crime -
Offenders, 2024-25*.

## Usage

``` r
offenders_age
```

## Format

An [abs_table](https://numbats.github.io/ozcrime/reference/abs_table.md)
(a tibble) with 714 rows and 5 columns:

- year:

  Integer giving the first calendar year of the financial year (1 July
  to 30 June), e.g. `2008` for 2008-09.

- sex:

  Factor with levels `Males`, `Females` and `Persons`. `Persons`
  includes offenders with an unknown sex.

- age:

  Factor giving the age group in years: `"10-14"`, `"15-17"`, `"18-19"`,
  then five-year groups to `"60-64"`, `"65+"` and `"Total"`. `"Total"`
  includes offenders with an unknown age, so it can exceed the sum of
  the groups.

- number:

  Number of offenders.

- rate:

  Offenders per 100,000 persons of the given sex and age group.

## Source

Australian Bureau of Statistics, *Recorded Crime - Offenders, 2024-25*,
Table 5 (data cube "1. Offenders, Australia").
<https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-offenders/2024-25>

## Details

An offender is counted once per year, however many offences they were
proceeded against for in that year. Age is the offender's age when
proceeded against.

The source table also has subtotals for ages 10-17 and 18 and over, and
the mean and median age. They are omitted here; the subtotals are sums
of the age groups.

The footnotes of the source table are stored with the data, together
with the rows and columns each applies to: see
`show_notes(offenders_age)`.

## See also

[`show_notes()`](https://numbats.github.io/ozcrime/reference/show_notes.md)
for the footnotes, and
[abs_table](https://numbats.github.io/ozcrime/reference/abs_table.md)
for the class.

Other offenders datasets:
[`offenders`](https://numbats.github.io/ozcrime/reference/offenders.md),
[`offenders_age_offence`](https://numbats.github.io/ozcrime/reference/offenders_age_offence.md)

## Examples

``` r
offenders_age
#> Table 5 Offenders, Age by sex, 2008–09 to 2024–25
#> # A tibble: 714 × 5
#>     year sex   age   number  rate
#>    <int> <fct> <fct>  <int> <dbl>
#>  1  2008 Males 10-14  14951 2104.
#>  2  2009 Males 10-14  15834 2228.
#>  3  2010 Males 10-14  14893 2096.
#>  4  2011 Males 10-14  13134 1845.
#>  5  2012 Males 10-14  11984 1680.
#>  6  2013 Males 10-14  10879 1517.
#>  7  2014 Males 10-14  11038 1529.
#>  8  2015 Males 10-14  11509 1577.
#>  9  2016 Males 10-14  11595 1553.
#> 10  2017 Males 10-14  11751 1527.
#> # ℹ 704 more rows
show_notes(offenders_age)
#> # A tibble: 9 × 5
#>   id    text                                                  scope row   column
#>   <chr> <chr>                                                 <chr> <chr> <chr> 
#> 1 NA    Cells in this table have been randomly adjusted to a… table  NA   NA    
#> 2 a     Rate per 100,000 persons aged 10 years and over for … colu…  NA   rate  
#> 3 b     Rates have been revised.                              cell  "yea… rate  
#> 4 b     Rates have been revised.                              cell  "yea… rate  
#> 5 b     Rates have been revised.                              cell  "yea… rate  
#> 6 b     Rates have been revised.                              cell  "yea… rate  
#> 7 b     Rates have been revised.                              cell  "yea… rate  
#> 8 c     Includes offenders with an unknown age.               row   "age… NA    
#> 9 d     Includes offenders with an unknown sex.               row   "sex… NA    
library(dplyr, warn.conflicts = FALSE)
offenders_age |>
  filter(sex == "Persons", year == 2024)
#> Table 5 Offenders, Age by sex, 2008–09 to 2024–25
#> # A tibble: 14 × 5
#>     year sex     age   number  rate
#>    <int> <fct>   <fct>  <int> <dbl>
#>  1  2024 Persons 10-14  15199  906.
#>  2  2024 Persons 15-17  29384 2916.
#>  3  2024 Persons 18-19  18659 2772.
#>  4  2024 Persons 20-24  41211 2291.
#>  5  2024 Persons 25-29  41951 2088.
#>  6  2024 Persons 30-34  43967 2144 
#>  7  2024 Persons 35-39  41509 2074.
#>  8  2024 Persons 40-44  36515 1940.
#>  9  2024 Persons 45-49  28113 1715.
#> 10  2024 Persons 50-54  21110 1251.
#> 11  2024 Persons 55-59  12250  794.
#> 12  2024 Persons 60-64   6980  455.
#> 13  2024 Persons 65+     7701  162.
#> 14  2024 Persons Total 344620 1420.
library(ggplot2)
# Age profile of offending rates, by year
offenders_age |>
  filter(sex != "Persons", age != "Total") |>
  ggplot(aes(age, rate, group = year, colour = year)) +
  geom_line() +
  facet_wrap(~sex) +
  labs(x = "Age group", y = "Offenders per 100,000", colour = "Year") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))
```
