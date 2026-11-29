# Tidy the Number series in ABS Recorded Crime - Victims, Table 9.
# Run from the package root with Rscript to create package data in data/.
# Or source this file and call tidy_victims_states() for a list of data frames.
# Requires: readxl, xml2, tibble, usethis.

victims_states_file <- file.path(
  "data-raw", "victims",
  "2. Victims of crime, states and territories (Tables 9 to 16).xlsx"
)

note_letters <- function(x) {
  if (is.na(x) || !nzchar(x)) return(character())
  hits <- regmatches(x, gregexpr("\\([a-z]{1,2}\\)", x, perl = TRUE))[[1]]
  if (!length(hits)) return(character())
  substring(hits, 2L, nchar(hits) - 1L)
}

remove_notes <- function(x) {
  if (is.na(x)) return(NA_character_)
  trimws(gsub("\\([a-z]{1,2}\\)", "", x, perl = TRUE))
}

# Excel stores the offence hierarchy in cell alignment, not leading spaces.
first_column_indents <- function(path, nrow) {
  styles <- xml2::read_xml(unz(path, "xl/styles.xml"))
  xfs <- xml2::xml_find_all(
    styles, ".//*[local-name()='cellXfs']/*[local-name()='xf']"
  )
  levels <- vapply(xfs, function(x) {
    alignment <- xml2::xml_find_first(x, "./*[local-name()='alignment']")
    indent <- xml2::xml_attr(alignment, "indent")
    if (is.na(indent)) 0L else as.integer(indent)
  }, integer(1))
  page <- xml2::read_xml(unz(path, "xl/worksheets/sheet2.xml"))
  cells <- xml2::xml_find_all(
    page, ".//*[local-name()='sheetData']/*[local-name()='row']/*[local-name()='c'][starts-with(@r, 'A')]"
  )
  refs <- xml2::xml_attr(cells, "r")
  cells <- cells[grepl("^A[0-9]+$", refs)]
  rows <- as.integer(sub("^A", "", refs[grepl("^A[0-9]+$", refs)]))
  styles <- xml2::xml_attr(cells, "s")
  styles[is.na(styles)] <- "0"
  out <- integer(nrow)
  valid <- rows <= nrow
  out[rows[valid]] <- levels[as.integer(styles[valid]) + 1L]
  out
}

tidy_victims_states <- function(path = victims_states_file) {
  stopifnot(file.exists(path))
  raw <- as.matrix(readxl::read_excel(
    path, sheet = "Table 9", col_names = FALSE,
    col_types = "text", .name_repair = "minimal"
  ))
  foot_start <- match("Footnotes", raw[, 1])
  if (is.na(foot_start)) stop("Footnotes marker absent in Table 9")
  indents <- first_column_indents(path, nrow(raw))

  definition_text <- raw[seq.int(foot_start + 1L, nrow(raw)), 1]
  definition_text <- definition_text[
    !is.na(definition_text) & grepl("^\\s*\\([a-z]{1,2}\\)", definition_text)
  ]
  definitions <- stats::setNames(
    sub("^\\s*\\([a-z]{1,2}\\)\\s*", "", definition_text),
    sub("^\\s*\\(([a-z]{1,2})\\).*", "\\1", definition_text)
  )

  # Build the data and retain source positions internally for the footnote map.
  data_rows <- list()
  source_rows <- integer()
  source_columns <- integer()
  state_rows <- integer()
  levels <- integer()
  state <- NA_character_
  state_row <- NA_integer_
  division <- NA_character_

  for (r in seq.int(6L, foot_start - 1L)) {
    label <- raw[r, 1]
    if (is.na(label) && !is.na(raw[r, 2])) {
      state <- remove_notes(raw[r, 2])
      state_row <- r
      next
    }
    if (is.na(label)) next
    level <- indents[r]
    if (level == 0L) division <- remove_notes(label)
    subdivision <- if (level > 0L) remove_notes(label) else NA_character_

    for (c in seq.int(2L, ncol(raw))) {
      value <- raw[r, c]
      if (is.na(value) || !nzchar(value)) next
      year <- as.integer(remove_notes(raw[5, c]))
      count <- suppressWarnings(as.numeric(value))
      if (is.na(count) && !value %in% c("np", "na")) {
        stop("Unexpected value at Table 9 row ", r, ", column ", c)
      }
      data_rows[[length(data_rows) + 1L]] <- tibble::tibble(
        year = year, state = state, division = division,
        subdivision = subdivision, count_of_crime = count
      )
      source_rows <- c(source_rows, r)
      source_columns <- c(source_columns, c)
      state_rows <- c(state_rows, state_row)
      levels <- c(levels, level)
    }
  }
  data <- do.call(rbind, data_rows)

  # Coordinates below refer to the tidy data frame: 1-based data rows and
  # 1-based columns, excluding the CSV header. Header and row notes expand to
  # every output cell they qualify. np/na entries preserve missingness codes.
  footnote_rows <- list()
  add_note <- function(identifier, definition, matching_rows, column) {
    if (is.na(definition) || !length(matching_rows)) return(invisible(NULL))
    footnote_rows[[length(footnote_rows) + 1L]] <<- tibble::tibble(
      footnote_letter = rep(identifier, length(matching_rows)),
      definition = rep(definition, length(matching_rows)),
      row = matching_rows,
      column = rep(column, length(matching_rows))
    )
    invisible(NULL)
  }

  for (r in seq_len(foot_start - 1L)) for (c in seq_len(ncol(raw))) {
    cell <- raw[r, c]
    letters <- unique(note_letters(cell))
    if (!length(letters) && (is.na(cell) || !cell %in% c("np", "na"))) next

    if (r == 5L && c >= 2L) {
      affected <- which(source_columns == c)
      output_column <- 1L                  # year
    } else if (r >= 6L && c == 2L && is.na(raw[r, 1])) {
      affected <- which(state_rows == r)
      output_column <- 2L                  # state
    } else if (r >= 6L && c == 1L) {
      affected <- which(source_rows == r)
      output_column <- if (indents[r] > 0L) 4L else 3L
    } else if (r >= 6L && c >= 2L) {
      affected <- which(source_rows == r & source_columns == c)
      output_column <- 5L                  # count_of_crime
    } else {
      next
    }
    for (letter in letters) {
      add_note(letter, unname(definitions[letter]), affected, output_column)
    }
    if (!is.na(cell) && cell %in% c("np", "na")) {
      meaning <- if (cell == "np") "not published" else "not applicable"
      add_note(cell, meaning, affected, output_column)
    }
  }
  footnotes <- do.call(rbind, footnote_rows)
  list(data = data, footnotes = footnotes)
}

write_victims_states <- function(path = victims_states_file) {
  result <- tidy_victims_states(path)
  victims_states_data <- result$data
  victims_states_footnotes <- result$footnotes
  usethis::use_data(victims_states_data, victims_states_footnotes,
                    overwrite = TRUE)
  invisible(result)
}

if (sys.nframe() == 0L) write_victims_states()
