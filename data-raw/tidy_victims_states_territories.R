# Tidy ABS Recorded Crime - Victims, states and territories (Tables 9-16).
# Retain Number cells only; rates and proportions can be derived separately.
# Run from the package root with Rscript to create two CSV files in data/.
# Or source this file and call tidy_victims_states() for a list of data frames.
# Requires: readxl, xml2, dplyr, tibble.

victims_states_file <- file.path(
  "data-raw", "victims",
  "2. Victims of crime, states and territories (Tables 9 to 16).xlsx"
)

note_letters <- function(x) {
  if (is.na(x) || !nzchar(x)) return(character())
  m <- gregexpr("\\([a-z]{1,2}\\)", x, perl = TRUE)
  hits <- regmatches(x, m)[[1]]
  if (!length(hits)) return(character())
  substring(hits, 2L, nchar(hits) - 1L)
}

remove_notes <- function(x) {
  if (is.na(x)) return(NA_character_)
  trimws(gsub("\\([a-z]{1,2}\\)", "", x, perl = TRUE))
}

# The hierarchy is encoded in Excel alignment styles, rather than leading spaces.
sheet_indents <- function(path, sheet_number, nrow, ncol) {
  styles <- xml2::read_xml(unz(path, "xl/styles.xml"))
  xfs <- xml2::xml_find_all(styles, ".//*[local-name()='cellXfs']/*[local-name()='xf']")
  levels <- vapply(xfs, function(x) {
    a <- xml2::xml_find_first(x, "./*[local-name()='alignment']")
    val <- xml2::xml_attr(a, "indent")
    if (is.na(val)) 0L else as.integer(val)
  }, integer(1))
  page <- xml2::read_xml(unz(path, sprintf("xl/worksheets/sheet%d.xml", sheet_number)))
  cells <- xml2::xml_find_all(page, ".//*[local-name()='sheetData']/*[local-name()='row']/*[local-name()='c']")
  out <- matrix(0L, nrow, ncol)
  refs <- xml2::xml_attr(cells, "r")
  col <- vapply(gsub("[0-9]", "", refs), function(s) {
    v <- utf8ToInt(s) - utf8ToInt("A") + 1L
    Reduce(function(a, b) a * 26L + b, v, init = 0L)
  }, integer(1))
  row <- as.integer(gsub("[A-Z]", "", refs))
  style <- xml2::xml_attr(cells, "s")
  style[is.na(style)] <- "0"
  ok <- row <= nrow & col <= ncol
  out[cbind(row[ok], col[ok])] <- levels[as.integer(style[ok]) + 1L]
  out
}

state_names <- c(
  NSW = "New South Wales", "Vic." = "Victoria", Qld = "Queensland",
  SA = "South Australia", WA = "Western Australia", "Tas." = "Tasmania",
  NT = "Northern Territory", ACT = "Australian Capital Territory"
)

tidy_victims_states <- function(path = victims_states_file) {
  stopifnot(file.exists(path))
  sheets <- paste("Table", 9:16)
  data_parts <- vector("list", length(sheets))
  footnote_parts <- vector("list", length(sheets))

  for (k in seq_along(sheets)) {
    sheet <- sheets[k]
    table_no <- 8L + k
    raw <- readxl::read_excel(path, sheet = sheet, col_names = FALSE,
                              col_types = "text", .name_repair = "minimal")
    raw <- as.matrix(raw)
    indents <- sheet_indents(path, k + 1L, nrow(raw), ncol(raw))
    foot_start <- match("Footnotes", raw[, 1])
    if (is.na(foot_start)) stop("Footnotes marker absent in ", sheet)
    metric_starts <- which(!is.na(raw[4, ]))
    number_end_col <- if (length(metric_starts) > 1L)
      metric_starts[2L] - 1L else ncol(raw)

    # Parse lettered definitions below the Footnotes marker. Other prose there
    # is contextual information, not a lettered footnote.
    note_rows <- seq.int(foot_start + 1L, nrow(raw))
    defs <- raw[note_rows, 1]
    is_def <- !is.na(defs) & grepl("^\\s*\\([a-z]{1,2}\\)", defs)
    def_text <- defs[is_def]
    letters <- sub("^\\s*\\(([a-z]{1,2})\\).*", "\\1", def_text)
    definitions <- sub("^\\s*\\([a-z]{1,2}\\)\\s*", "", def_text)
    definition_map <- stats::setNames(definitions, letters)

    # Each identifier points to the exact worksheet position where it appears.
    # Include np/na cells so no source missingness code is lost from numeric data.
    notes <- list()
    if (table_no != 10L) for (r in seq_len(foot_start - 1L))
      for (c in seq_len(number_end_col)) {
      cell <- raw[r, c]
      for (letter in unique(note_letters(cell))) {
        notes[[length(notes) + 1L]] <- tibble::tibble(
          worksheet_index = k + 1L, row = r, column = c,
          letter = letter, definition = unname(definition_map[letter])
        )
      }
      if (!is.na(cell) && cell %in% c("np", "na")) {
        notes[[length(notes) + 1L]] <- tibble::tibble(
          worksheet_index = k + 1L, row = r, column = c,
          letter = cell,
          definition = if (cell == "np") "not published" else "not applicable"
        )
      }
    }
    footnote_parts[[k]] <- dplyr::bind_rows(notes)

    if (table_no == 10L) next
    time_columns <- table_no %in% c(9L, 10L, 15L)
    section_is_state <- table_no %in% c(9L, 10L, 15L)
    row_dimension <- switch(as.character(table_no),
      "9" = "division", "10" = "division", "11" = "age_at_report",
      "12" = "location", "13" = "weapon_use", "14" = "outcome_of_investigation",
      "15" = "time_to_report", "16" = "age_at_incident")
    state <- division <- subdivision <- sex <- NA_character_
    stack <- character()
    rows <- list()

    for (r in seq.int(6L, foot_start - 1L)) {
      a <- raw[r, 1]
      b <- raw[r, 2]
      values <- raw[r, -1]
      has_values <- any(!is.na(values) & grepl("^(?:[0-9]|np$|na$|\\.\\.$|\\*+$)",
                                               values, ignore.case = TRUE))

      # Section names are in B and all data columns are empty.
      if (is.na(a) && !is.na(b) && !has_values) {
        if (section_is_state) {
          state <- remove_notes(b)
          sex <- NA_character_
        } else {
          section_division <- remove_notes(b)
          if (grepl("^(Armed robbery|Unarmed robbery)$", section_division)) {
            division <- "Robbery"
            subdivision <- section_division
          } else if (grepl("^Burglary - ", section_division)) {
            division <- "Burglary"
            subdivision <- sub("^Burglary - ", "", section_division)
          } else {
            division <- section_division
            subdivision <- NA_character_
          }
          sex <- NA_character_
        }
        stack <- character()
        next
      }
      if (is.na(a)) next
      label <- remove_notes(a)
      if (table_no %in% c(11L, 15L, 16L) &&
          label %in% c("Males", "Females", "Persons") && !has_values) {
        sex <- label
        stack <- character()
        next
      }
      if (!has_values) next

      level <- indents[r, 1] + 1L
      if (length(stack) >= level) stack <- stack[seq_len(level - 1L)]
      stack[level] <- label
      if (table_no %in% c(9L, 10L)) {
        division <- stack[1]
        subdivision <- if (level > 1L) label else NA_character_
      }
      if (table_no %in% c(15L, 16L)) {
        division <- "Sexual assault"
        subdivision <- NA_character_
      }

      for (c in seq.int(2L, ncol(raw))) {
        if (c > number_end_col) next
        v <- raw[r, c]
        if (is.na(v) || !nzchar(v)) next
        head <- raw[5, c]
        if (is.na(head)) next
        if (time_columns) {
          year <- as.integer(remove_notes(head))
        } else {
          year <- 2025L
          state <- unname(state_names[remove_notes(head)])
          if (is.na(state)) stop("Unknown state header in ", sheet, ": ", head)
        }
        rows[[length(rows) + 1L]] <- tibble::tibble(
          year = year, state = state, division = division,
          subdivision = subdivision, sex = sex,
          row_dimension = row_dimension, category = label,
          count_of_crime = suppressWarnings(as.numeric(v))
        )
      }
    }
    data_parts[[k]] <- dplyr::bind_rows(rows)
  }
  list(data = dplyr::bind_rows(data_parts),
       footnotes = dplyr::bind_rows(footnote_parts))
}

write_victims_states <- function(path = victims_states_file, output_dir = "data") {
  result <- tidy_victims_states(path)
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(result$data, file.path(output_dir, "victims_states_data.csv"),
                   row.names = FALSE, na = "")
  utils::write.csv(result$footnotes,
                   file.path(output_dir, "victims_states_footnotes.csv"),
                   row.names = FALSE, na = "")
  invisible(result)
}

if (sys.nframe() == 0L) write_victims_states()
