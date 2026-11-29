# ANZSOC 2011 offence codes

A lookup table of four-digit group codes and their division,
subdivision, and group names from the Australian and New Zealand
Standard Offence Classification (ANZSOC), 2011, with concordant 2023
codes.

## Usage

``` r
anzsoc_codes_2011
```

## Format

A tibble with 229 rows and 5 columns:

- code:

  Four-digit 2011 offence group code stored as a character string, with
  leading zeros preserved (for example, `"0111"`).

- division:

  Character name of the division containing the group, without its
  two-digit code.

- subdivision:

  Character name of the subdivision containing the group, without its
  three-digit code.

- group:

  Character name of the offence group, without its four-digit code.

- code_2023:

  Four-digit 2023 code stored as a character string, from the ABS
  2011-to-2023 concordance. Multiple matches have separate rows with the
  same group details. `NA` means no concordance is supplied or
  applicable.

## Source

Australian Bureau of Statistics, [Australian and New Zealand Standard
Offence Classification (ANZSOC),
2011](https://www.abs.gov.au/statistics/classifications/australian-and-new-zealand-standard-offence-classification-anzsoc/2011),
Supplementary codes download; and [ANZSOC,
2023](https://www.abs.gov.au/statistics/classifications/australian-and-new-zealand-standard-offence-classification-anzsoc/2023),
concordance download.

## Details

The table contains 131 groups from "Table 3" (Divisions, Subdivisions
and Groups) in the 2011 "Supplementary codes" workbook. Each concordant
code has a separate row, with repeated group details for multiple
matches. Groups without a mapping have one row with `NA`. Division and
subdivision headings are carried down to their groups. Codes are stored
as character strings with leading zeros restored; division names use
sentence case; other names retain the source spelling and
capitalisation. Supplementary "not further defined" codes are not
included as rows.

Concordances come from the sheet "2011-2023" in "ANZSOC concordances
2011 and 2023.xlsx", available with the 2023 release. They are not
necessarily one-to-one or reversible. All listed target codes are
retained, including supplementary codes that do not appear as rows in
[anzsoc_codes_2023](https://numbats.github.io/ozcrime/reference/anzsoc_codes_2023.md).

## See also

[anzsoc_codes_2023](https://numbats.github.io/ozcrime/reference/anzsoc_codes_2023.md)

## Examples

``` r
head(anzsoc_codes_2011)
#> # A tibble: 6 × 5
#>   code  division                      subdivision                group code_2023
#>   <chr> <chr>                         <chr>                      <chr> <chr>    
#> 1 0111  Homicide and related offences Murder                     Murd… 0110     
#> 2 0121  Homicide and related offences Attempted murder           Atte… 0120     
#> 3 0131  Homicide and related offences Manslaughter and driving … Mans… 0131     
#> 4 0132  Homicide and related offences Manslaughter and driving … Driv… 0132     
#> 5 0211  Acts intended to cause injury Assault                    Seri… 0210     
#> 6 0211  Acts intended to cause injury Assault                    Seri… 0211     
subset(anzsoc_codes_2011, code == "0111")
#> # A tibble: 1 × 5
#>   code  division                      subdivision group  code_2023
#>   <chr> <chr>                         <chr>       <chr>  <chr>    
#> 1 0111  Homicide and related offences Murder      Murder 0110     
subset(anzsoc_codes_2011, code == "0211")
#> # A tibble: 6 × 5
#>   code  division                      subdivision group                code_2023
#>   <chr> <chr>                         <chr>       <chr>                <chr>    
#> 1 0211  Acts intended to cause injury Assault     Serious assault res… 0210     
#> 2 0211  Acts intended to cause injury Assault     Serious assault res… 0211     
#> 3 0211  Acts intended to cause injury Assault     Serious assault res… 0212     
#> 4 0211  Acts intended to cause injury Assault     Serious assault res… 0220     
#> 5 0211  Acts intended to cause injury Assault     Serious assault res… 0221     
#> 6 0211  Acts intended to cause injury Assault     Serious assault res… 0222     
```
