

# ozcrime <img src="man/figures/jimjam.png" align="right" width="139" style="padding-inline-start: 1rem;" alt="ozcrime hex sticker" />

**ozcrime** is an R package providing tidy Australian crime data. The
idea grew out of [OceaniaR 2026 issue
\#11](https://github.com/StatSocAus/oceaniar-2026/issues/11).

The package contains datasets from the Australian Bureau of Statistics
(ABS) publication *Recorded Crime – Offenders, 2024–25*, and lookup
tables for the Australian and New Zealand Standard Offence
Classification (ANZSOC).

## Installation

You can install the development version from GitHub:

``` r
# install.packages("pak")
pak::pak("numbats/ozcrime")
```

## Datasets

| Dataset | Contents |
|:---|:---|
| `offenders` | Offenders by principal offence, sex and state, 2008–09 to 2024–25 |
| `offenders_age` | Offenders by age and sex, Australia, 2008–09 to 2024–25 |
| `offenders_age_offence` | Offenders by principal offence and age, Australia, 2023–24 and 2024–25 |
| `victims_state` | Victim counts and available rates by offence and state, 1993–2025 |
| `anzsoc_codes_2023` | ANZSOC 2023 offence codes, with concordant 2011 codes |
| `anzsoc_codes_2011` | ANZSOC 2011 offence codes, with concordant 2023 codes |

## ABS tables with footnotes

The offenders datasets are `abs_table` objects: tibbles that also carry
the title, source and footnotes of the original ABS table. Each footnote
records the rows and columns it applies to. `victims_state` uses the same
class for its title and source, but does not include footnotes.

``` r
library(ozcrime)
offenders_age
```

    Table 5 Offenders, Age by sex, 2008–09 to 2024–25
    # A tibble: 714 × 5
        year sex   age   number  rate
       <int> <fct> <fct>  <int> <dbl>
     1  2008 Males 10-14  14951 2104.
     2  2009 Males 10-14  15834 2228.
     3  2010 Males 10-14  14893 2096.
     4  2011 Males 10-14  13134 1845.
     5  2012 Males 10-14  11984 1680.
     6  2013 Males 10-14  10879 1517.
     7  2014 Males 10-14  11038 1529.
     8  2015 Males 10-14  11509 1577.
     9  2016 Males 10-14  11595 1553.
    10  2017 Males 10-14  11751 1527.
    # ℹ 704 more rows

Use `show_notes()` to extract the footnotes as a tibble, or print with
`show_notes = TRUE` to see the footnote markers alongside the data.

``` r
persons_2024 <- subset(offenders_age, year == 2024 & sex == "Persons")
print(persons_2024, show_notes = TRUE)
```

    Table 5 Offenders, Age by sex, 2008–09 to 2024–25
    # A tibble: 14 × 6
        year sex     age   number `rate(a)` notes 
       <int> <fct>   <fct>  <int>     <dbl> <chr> 
     1  2024 Persons 10-14  15199      906. (d)   
     2  2024 Persons 15-17  29384     2916. (d)   
     3  2024 Persons 18-19  18659     2772. (d)   
     4  2024 Persons 20-24  41211     2291. (d)   
     5  2024 Persons 25-29  41951     2088. (d)   
     6  2024 Persons 30-34  43967     2144  (d)   
     7  2024 Persons 35-39  41509     2074. (d)   
     8  2024 Persons 40-44  36515     1940. (d)   
     9  2024 Persons 45-49  28113     1715. (d)   
    10  2024 Persons 50-54  21110     1251. (d)   
    11  2024 Persons 55-59  12250      794. (d)   
    12  2024 Persons 60-64   6980      455. (d)   
    13  2024 Persons 65+     7701      162. (d)   
    14  2024 Persons Total 344620     1420. (c)(d)

    Cells in this table have been randomly adjusted to avoid the release of confidential data. Discrepancies
        may occur between sums of the component items and totals.
    (a) Rate per 100,000 persons aged 10 years and over for the sex and age group of interest.
    (b) Rates have been revised.
    (c) Includes offenders with an unknown age.
    (d) Includes offenders with an unknown sex.

## Contributing

Suggestions for UI design, public datasets, reliable download methods,
data dictionaries and package design are welcome. Please [open an
issue](https://github.com/numbats/ozcrime/issues) or submit a pull
request at <https://github.com/numbats/ozcrime>. First-time contributors
are welcome.
