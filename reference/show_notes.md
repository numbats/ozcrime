# Footnotes of an ABS table

Footnotes of an ABS table

## Usage

``` r
show_notes(x, ...)
```

## Arguments

- x:

  An
  [abs_table](https://numbats.github.io/ozcrime/reference/abs_table.md).

- ...:

  Not used.

## Value

A tibble of footnotes with columns `id`, `text`, `scope`, `row` and
`column`; see
[`abs_table()`](https://numbats.github.io/ozcrime/reference/abs_table.md).

## See also

[abs_table](https://numbats.github.io/ozcrime/reference/abs_table.md)
for the class and its print method.

## Examples

``` r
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
```
