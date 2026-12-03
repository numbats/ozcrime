# Rebuild data/victims_state.rda from Tables 9 and 10 of Recorded Crime - Victims, 2025.
# Run from the package root: Rscript data-raw/victims_state.R
# The workbook is normally kept at data-raw/victims/ and ignored by Git.

# Load the package's abs_table class and print method before rebuilding data.
pkgload::load_all(".", quiet = TRUE)

victims_state_file <- file.path(
  "data-raw", "victims",
  "2. Victims of crime, states and territories (Tables 9 to 16).xlsx"
)

get_victims_state_file <- function(path = victims_state_file) {
  if (file.exists(path)) return(path)
  files <- readabs::show_available_files("recorded-crime-victims")
  selected <- which(grepl("^2[.] Victims of crime, states and territories", files$label))
  if (length(selected) != 1L) stop("Could not find the states and territories data cube")
  readabs::download_abs_data_cube(
    "recorded-crime-victims", cube = files$file[selected], path = tempdir()
  )
}

# Excel cell alignment distinguishes offence subdivisions from their parent
# divisions; readxl does not expose that formatting.
victims_state_indents <- function(path, sheet, n_rows) {
  styles <- xml2::read_xml(unz(path, "xl/styles.xml"))
  xfs <- xml2::xml_find_all(styles, ".//*[local-name()='cellXfs']/*[local-name()='xf']")
  indents <- vapply(xfs, function(x) {
    alignment <- xml2::xml_find_first(x, "./*[local-name()='alignment']")
    value <- xml2::xml_attr(alignment, "indent")
    if (is.na(value)) 0L else as.integer(value)
  }, integer(1))
  sheet_index <- match(sheet, readxl::excel_sheets(path))
  sheet_xml <- xml2::read_xml(unz(path, paste0("xl/worksheets/sheet", sheet_index, ".xml")))
  cells <- xml2::xml_find_all(
    sheet_xml, ".//*[local-name()='sheetData']/*[local-name()='row']/*[local-name()='c']"
  )
  refs <- xml2::xml_attr(cells, "r")
  first_column <- grepl("^A[0-9]+$", refs)
  rows <- as.integer(sub("^A", "", refs[first_column]))
  styles <- xml2::xml_attr(cells[first_column], "s")
  styles[is.na(styles)] <- "0"
  result <- integer(n_rows)
  valid <- rows <= n_rows
  result[rows[valid]] <- indents[as.integer(styles[valid]) + 1L]
  result
}

# Keep the source wording and the location of each lettered marker, then
# translate sheet locations into conditions on the tidy columns. As with the
# offenders tables, one footnote can have several locations.
victims_state_notes <- function(raw, sheet, value, indent, footnotes, divisions) {
  footer <- raw[(footnotes + 1L):nrow(raw), 1]
  footer <- footer[!is.na(footer) & !grepl("^©", footer)]
  lead <- "^\\(([a-z]{1,2})\\)"
  labelled <- grepl(lead, footer)
  notes <- tibble::tibble(
    id = ifelse(labelled, sub(paste0(lead, ".*"), "\\1", footer), NA_character_),
    text = trimws(sub(lead, "", footer))
  )
  ids <- notes$id[!is.na(notes$id)]
  strip_notes <- function(x) trimws(gsub("\\s*\\([a-z]{1,2}\\)", "", x))
  markers <- function(x) {
    found <- regmatches(x, gregexpr("\\(([a-z]{1,2})\\)", x))[[1]]
    intersect(gsub("[()]", "", found), ids)
  }
  locations <- list()
  add_location <- function(ids, row = NA_character_, column = NA_character_) {
    for (id in ids) {
      locations[[length(locations) + 1L]] <<- tibble::tibble(id, row, column)
    }
  }
  # Table 10 contains only a subset of the Table 9 offences. Its year and
  # state markers must not spill into the other offences after the join.
  rate_scope <- if (value == "rate") {
    sprintf('offence %%in%% c(%s)',
      paste(sprintf('"%s"', divisions), collapse = ", "))
  }
  scope_rate <- function(row) {
    if (value == "rate") paste(row, "&", rate_scope) else row
  }

  # Table 10 marks its title with the rate definition. Calendar-year markers
  # apply to that year's measure; state headings apply to all offences there.
  # Its Victoria extraction note (o) is on Assault although the text mentions
  # sexual assault; retain the workbook's marker location.
  add_location(markers(raw[2, 1]), column = value)
  for (c in 2:ncol(raw)) {
    add_location(markers(raw[5, c]),
      row = scope_rate(paste("year ==", strip_notes(raw[5, c]))), column = value)
  }
  state <- division <- NA_character_
  for (r in 6:(footnotes - 1L)) {
    label <- raw[r, 1]
    if (is.na(label) && !is.na(raw[r, 2])) {
      state <- strip_notes(raw[r, 2])
      add_location(markers(raw[r, 2]), row = scope_rate(sprintf('state == "%s"', state)),
        column = value)
      next
    }
    if (is.na(label)) next
    label <- strip_notes(label)
    if (indent[r] == 0L) division <- label
    offence <- if (indent[r] > 0L) {
      sprintf('offence == "%s" & !is.na(subdivision) & subdivision == "%s"', division, label)
    } else {
      sprintf('offence == "%s"', division)
    }
    add_location(markers(raw[r, 1]),
      row = sprintf('state == "%s" & %s', state, offence), column = value)
  }
  locations <- dplyr::bind_rows(locations)
  missing <- setdiff(ids, locations$id)
  # Table 9 footnote (r) names Victoria's burglary data but has no marker
  # in the source sheet. Attach it to the row it describes.
  if (sheet == "Table 9" && "r" %in% missing) {
    locations <- dplyr::bind_rows(locations, tibble::tibble(
      id = "r",
      row = 'state == "Victoria" & offence == "Burglary"',
      column = value
    ))
    missing <- setdiff(missing, "r")
  }
  if (length(missing)) stop("Unlocated footnotes in ", sheet, ": ", toString(missing))

  notes <- dplyr::left_join(notes, locations, by = "id", relationship = "many-to-many")
  # Unlettered notes are table-wide, except the count table's definition of
  # a victim, which describes the number measure.
  notes$column[is.na(notes$id) & grepl("^The definition of a victim", notes$text)] <- value
  notes$scope <- dplyr::case_when(
    !is.na(notes$row) & !is.na(notes$column) ~ "cell",
    !is.na(notes$row) ~ "row",
    !is.na(notes$column) ~ "column",
    .default = "table"
  )
  dplyr::distinct(notes[c("id", "text", "scope", "row", "column")])
}

read_victims_state_table <- function(path, sheet, value) {
  raw <- as.matrix(readxl::read_excel(
    path, sheet = sheet, col_names = FALSE, col_types = "text",
    .name_repair = "minimal"
  ))
  if (unname(raw[3, 1]) != "Recorded Crime – Victims, 2025") {
    stop("Expected the Recorded Crime - Victims, 2025 workbook")
  }
  footnotes <- match("Footnotes", raw[, 1])
  if (is.na(footnotes)) stop(sheet, " has no Footnotes marker")
  indent <- victims_state_indents(path, sheet, nrow(raw))
  strip_notes <- function(x) trimws(gsub("\\s*\\([a-z]{1,2}\\)", "", x))
  years <- as.integer(strip_notes(raw[5, -1]))
  if (length(years) != 33L || !identical(years, 1993:2025)) {
    stop("Unexpected calendar-year headers in ", sheet)
  }

  rows <- list()
  state <- division <- NA_character_
  for (r in 6:(footnotes - 1L)) {
    label <- raw[r, 1]
    if (is.na(label) && !is.na(raw[r, 2])) {
      state <- strip_notes(raw[r, 2])
      next
    }
    if (is.na(label)) next
    label <- strip_notes(label)
    if (indent[r] == 0L) division <- label
    subdivision <- if (indent[r] > 0L) label else NA_character_
    values <- raw[r, -1]
    measure <- suppressWarnings(as.numeric(values))
    invalid <- is.na(measure) & !is.na(values) & !values %in% c("np", "na")
    if (any(invalid)) stop("Unexpected value in ", sheet, " row ", r)
    rows[[length(rows) + 1L]] <- tibble::tibble(
      year = years, state = state, division = division,
      subdivision = subdivision, !!value := measure
    )
  }
  result <- dplyr::bind_rows(rows)
  expected_rows <- if (sheet == "Table 9") 4224L else 1848L
  keys <- c("year", "state", "division", "subdivision")
  if (nrow(result) != expected_rows ||
      anyNA(result[c("year", "state", "division")]) ||
      anyDuplicated(result[keys])) {
    stop("Unexpected ", sheet, " dimensions or duplicate observations")
  }
  list(data = result, notes = victims_state_notes(
    raw, sheet, value, indent, footnotes, unique(result$division)
  ))
}

tidy_victims_state <- function(path = get_victims_state_file()) {
  counts <- read_victims_state_table(path, "Table 9", "number")
  rates <- read_victims_state_table(path, "Table 10", "rate")
  keys <- c("year", "state", "division", "subdivision")
  if (nrow(dplyr::anti_join(rates$data, counts$data, by = keys, na_matches = "na")) > 0L) {
    stop("Table 10 contains offence categories absent from Table 9")
  }
  data <- dplyr::left_join(counts$data, rates$data, by = keys, na_matches = "na") |>
    dplyr::mutate(rate = round(rate, 1)) |>
    dplyr::rename(offence = division)

  # ABS victim categories do not all coincide with ANZSOC 2023 divisions.
  # Match each source label to its containing division in the lookup table.
  offence_divisions <- tibble::tribble(
    ~offence, ~anzsoc_division,
    "Homicide", "Homicide",
    "Assault", "Assault",
    "Sexual assault", "Sexual offences",
    "Kidnapping/abduction", "Harm or endanger persons",
    "Robbery", "Robbery, blackmail, and extortion",
    "Blackmail/other extortion", "Robbery, blackmail, and extortion",
    "Burglary", "Burglary",
    "Motor vehicle theft", "Theft",
    "Other theft", "Theft"
  )
  division_codes <- anzsoc_codes_2023 |>
    dplyr::transmute(anzsoc_division = division, division = substr(code, 1, 2)) |>
    dplyr::distinct()
  if (anyDuplicated(division_codes$anzsoc_division) ||
      !setequal(data$offence, offence_divisions$offence)) {
    stop("Victim offence categories do not match ANZSOC 2023 divisions")
  }
  data <- data |>
    dplyr::left_join(offence_divisions, by = "offence") |>
    dplyr::left_join(division_codes, by = "anzsoc_division") |>
    dplyr::select(year, state, division, offence, subdivision, number, rate)
  if (anyNA(data$division) || nrow(data) != nrow(counts$data)) {
    stop("Could not match all victim offences to ANZSOC 2023 divisions: ",
      toString(unique(data$offence[is.na(data$division)])),
      "; rows: ", nrow(data), " (expected ", nrow(counts$data), ")")
  }

  # Letter ids restart in Table 10. Reuse the Table 9 id when the wording is
  # the same; distinguish rate-only notes from differently worded count notes.
  note_key <- function(x) trimws(gsub("[.[:space:]]+", " ", x))
  common <- match(note_key(rates$notes$text), note_key(counts$notes$text))
  shared <- !is.na(common) & !is.na(rates$notes$id)
  rates$notes$id[shared] <- counts$notes$id[common[shared]]
  rates$notes$text[shared] <- counts$notes$text[common[shared]]
  rates$notes$id[!shared & !is.na(rates$notes$id)] <-
    paste0("rate-", rates$notes$id[!shared & !is.na(rates$notes$id)])
  notes <- dplyr::distinct(dplyr::bind_rows(counts$notes, rates$notes))
  abs_table(
    data,
    title = "Tables 9-10 Victims and victimisation rates, Selected offences by states and territories, 1993–2025",
    source = paste0("Recorded Crime – Victims, 2025 (", basename(path), ")"),
    notes = notes
  )
}

write_victims_state <- function(path = get_victims_state_file(), output = "data/victims_state.rda") {
  victims_state <- tidy_victims_state(path)
  dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
  save(victims_state, file = output, compress = "xz")
  invisible(victims_state)
}

if (sys.nframe() == 0L) write_victims_state()
