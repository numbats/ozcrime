# ANZSOC 2023 offence codes

A lookup table of four-digit group codes and their division,
subdivision, and group names from the Australian and New Zealand
Standard Offence Classification (ANZSOC), 2023, with concordant 2011
codes.

## Usage

``` r
anzsoc_codes_2023
```

## Format

A tibble with 227 rows and 5 columns:

- code:

  Four-digit 2023 offence group code stored as a character string, with
  leading zeros preserved (for example, `"0110"`).

- division:

  Character name of the division containing the group, without its
  two-digit code.

- subdivision:

  Character name of the subdivision containing the group, without its
  three-digit code.

- group:

  Character name of the offence group, without its four-digit code.

- code_2011:

  Four-digit 2011 code stored as a character string, from the ABS
  2023-to-2011 concordance. Multiple matches have separate rows with the
  same group details. `NA` means no concordance is supplied or
  applicable.

## Source

Australian Bureau of Statistics, [Australian and New Zealand Standard
Offence Classification (ANZSOC),
2023](https://www.abs.gov.au/statistics/classifications/australian-and-new-zealand-standard-offence-classification-anzsoc/2023),
classification structure and concordance downloads.

## Details

The table contains 168 groups, including code `9999` (Unknown), with one
row per concordant code and repeated group details for multiple matches.
Supplementary "not further defined" codes from the separate four-digit
structure sheet are not included as rows. In group names, "nec" means
"not elsewhere classified".

The structure comes from the sheet "Structure 2023" in the ABS workbook
"ANZSOC 2023 classification structure.xlsx". Division and subdivision
headings are carried down to their groups, and heading rows and the
copyright notice are removed. Codes are separated from names.

Concordances come from the sheet "2023-2011" in "ANZSOC concordances
2011 and 2023.xlsx". They are not necessarily one-to-one or reversible.
All listed target codes are retained, including supplementary codes that
do not appear as rows in
[anzsoc_codes_2011](https://numbats.github.io/ozcrime/reference/anzsoc_codes_2011.md).
Code `0444` (Coercive control) is marked "not applicable" in the
concordance, and `9999` is absent; both have `NA` mappings.

## See also

[anzsoc_codes_2011](https://numbats.github.io/ozcrime/reference/anzsoc_codes_2011.md)

## Examples

``` r
head(anzsoc_codes_2023)
#> # A tibble: 6 × 5
#>   code  division subdivision                           group           code_2011
#>   <chr> <chr>    <chr>                                 <chr>           <chr>    
#> 1 0110  Homicide Murder                                Murder          0111     
#> 2 0120  Homicide Attempted murder                      Attempted murd… 0121     
#> 3 0131  Homicide Manslaughter or driving causing death Manslaughter    0131     
#> 4 0132  Homicide Manslaughter or driving causing death Driving causin… 0132     
#> 5 0211  Assault  Serious assault                       Choking and st… 0211     
#> 6 0212  Assault  Serious assault                       Other serious … 0211     
subset(anzsoc_codes_2023, code == "0110")
#> # A tibble: 1 × 5
#>   code  division subdivision group  code_2011
#>   <chr> <chr>    <chr>       <chr>  <chr>    
#> 1 0110  Homicide Murder      Murder 0111     

# A group can have more than one concordant code.
subset(anzsoc_codes_2023, code == "0212")
#> # A tibble: 2 × 5
#>   code  division subdivision     group                 code_2011
#>   <chr> <chr>    <chr>           <chr>                 <chr>    
#> 1 0212  Assault  Serious assault Other serious assault 0211     
#> 2 0212  Assault  Serious assault Other serious assault 0212     
```
