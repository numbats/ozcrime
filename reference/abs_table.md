# ABS table with footnotes

A tibble holding data from an ABS table, together with the table's
title, its source and its footnotes. Footnotes keep the location of
their markers in the original table, so it is clear which rows and
columns each one applies to.

## Usage

``` r
abs_table(
  .data = tibble::tibble(),
  title = NA_character_,
  source = NA_character_,
  notes = empty_notes()
)
```

## Arguments

- .data:

  A data frame.

- title:

  Title of the source table.

- source:

  Publication (and data cube) the table comes from.

- notes:

  A data frame of footnotes with one row per location, and columns:

  id

  :   Footnote marker, e.g. `"a"`; `NA` for notes that apply to the
      whole table without a marker.

  text

  :   Text of the footnote.

  scope

  :   Where the note applies: `"table"`, `"column"`, `"row"`, `"block"`
      (a group of rows) or `"cell"` (rows within a column).

  row

  :   Rows the note applies to, as an R condition such as
      `sex == "Persons"`; `NA` if it applies to all rows.

  column

  :   Column the note applies to; `NA` if it applies to all columns.

## Value

An object of class `ozcrime::abs_table`, which is also a tibble. Its
properties are accessed with `@`, e.g. `x@title`, or with
[`show_notes()`](https://numbats.github.io/ozcrime/reference/show_notes.md).

## Printing

An `abs_table` prints as its title followed by the tibble. With
`print(x, show_notes = TRUE)`, footnote markers are added where they
apply: to the title (whole table), to column names (whole columns), and
in an extra `notes` column for rows and cells. The footnotes are listed
below the table.

## See also

[`show_notes()`](https://numbats.github.io/ozcrime/reference/show_notes.md)
to extract the footnotes.
