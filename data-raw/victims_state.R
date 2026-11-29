# Rebuild data/victims_state.rda from Table 9 of Recorded Crime - Victims, 2025.
# Run from the package root: Rscript data-raw/victims_state.R
# The workbook is normally kept at data-raw/victims/ and ignored by Git.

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
victims_state_indents <- function(path, n_rows) {
  styles <- xml2::read_xml(unz(path, "xl/styles.xml"))
  xfs <- xml2::xml_find_all(styles, ".//*[local-name()='cellXfs']/*[local-name()='xf']")
  indents <- vapply(xfs, function(x) {
    alignment <- xml2::xml_find_first(x, "./*[local-name()='alignment']")
    value <- xml2::xml_attr(alignment, "indent")
    if (is.na(value)) 0L else as.integer(value)
  }, integer(1))
  sheet <- xml2::read_xml(unz(path, "xl/worksheets/sheet2.xml"))
  cells <- xml2::xml_find_all(
    sheet, ".//*[local-name()='sheetData']/*[local-name()='row']/*[local-name()='c']"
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

tidy_victims_state <- function(path = get_victims_state_file()) {
  raw <- as.matrix(readxl::read_excel(
    path, sheet = "Table 9", col_names = FALSE, col_types = "text",
    .name_repair = "minimal"
  ))
  if (unname(raw[3, 1]) != "Recorded Crime – Victims, 2025") {
    stop("Expected the Recorded Crime - Victims, 2025 workbook")
  }
  footnotes <- match("Footnotes", raw[, 1])
  if (is.na(footnotes)) stop("Table 9 has no Footnotes marker")
  indent <- victims_state_indents(path, nrow(raw))
  strip_notes <- function(x) trimws(gsub("\\s*\\([a-z]{1,2}\\)", "", x))
  years <- as.integer(strip_notes(raw[5, -1]))
  if (length(years) != 33L || !identical(range(years), c(1993L, 2025L))) {
    stop("Unexpected calendar-year headers in Table 9")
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
    number <- suppressWarnings(as.numeric(values))
    invalid <- is.na(number) & !is.na(values) & !values %in% c("np", "na")
    if (any(invalid)) stop("Unexpected count in Table 9 row ", r)
    rows[[length(rows) + 1L]] <- tibble::tibble(
      year = years, state = state, division = division,
      subdivision = subdivision, number = number
    )
  }
  victims_state <- dplyr::bind_rows(rows)
  if (nrow(victims_state) != 4224L ||
      anyNA(victims_state[c("year", "state", "division")]) ||
      anyDuplicated(victims_state[c("year", "state", "division", "subdivision")])) {
    stop("Unexpected Table 9 dimensions or duplicate observations")
  }
  victims_state
}

write_victims_state <- function(path = get_victims_state_file(), output = "data/victims_state.rda") {
  victims_state <- tidy_victims_state(path)
  dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
  save(victims_state, file = output, compress = "xz")
  invisible(victims_state)
}

if (sys.nframe() == 0L) write_victims_state()
