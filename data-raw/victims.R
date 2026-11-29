# Tidy all eight state and territory tables in Recorded Crime - Victims, 2025.
# Run from the package root: Rscript data-raw/victims.R
# The workbook is kept as the source; the output is a named list of abs_tables.

pkgload::load_all(here::here(), quiet = TRUE)

victims_states_file <- here::here(
  "data-raw", "victims",
  "2. Victims of crime, states and territories (Tables 9 to 16).xlsx"
)

# Excel uses alignment rather than spaces to distinguish nested row labels.
sheet_indents <- function(path, sheet, n) {
  styles <- xml2::read_xml(unz(path, "xl/styles.xml"))
  xfs <- xml2::xml_find_all(styles, ".//*[local-name()='cellXfs']/*[local-name()='xf']")
  levels <- vapply(xfs, function(x) {
    a <- xml2::xml_find_first(x, "./*[local-name()='alignment']")
    v <- xml2::xml_attr(a, "indent")
    if (is.na(v)) 0L else as.integer(v)
  }, integer(1))
  page <- xml2::read_xml(unz(path, sprintf("xl/worksheets/sheet%d.xml", sheet)))
  cells <- xml2::xml_find_all(page, ".//*[local-name()='sheetData']/*[local-name()='row']/*[local-name()='c']")
  refs <- xml2::xml_attr(cells, "r")
  keep <- grepl("^A[0-9]+$", refs)
  rows <- as.integer(sub("^A", "", refs[keep]))
  out <- integer(n)
  valid <- rows <= n
  style <- xml2::xml_attr(cells[keep], "s")
  style[is.na(style)] <- "0"
  out[rows[valid]] <- levels[as.integer(style[valid]) + 1L]
  out
}

victim_states <- c(
  "New South Wales", "Victoria", "Queensland", "South Australia",
  "Western Australia", "Tasmania", "Northern Territory",
  "Australian Capital Territory"
)
state_short <- setNames(c("NSW", "Vic.", "Qld", "SA", "WA", "Tas.", "NT", "ACT"), victim_states)

# Use the 2011 classification underlying the historical victims series.
# The workbook's selected offences are generally subdivisions, not groups.
offence_aliases <- c(
  "Homicide" = "Homicide and related offences",
  "Murder" = "Murder", "Attempted murder" = "Attempted murder",
  "Manslaughter" = "Manslaughter and driving causing death",
  "Assault" = "Assault", "Sexual assault" = "Sexual assault",
  "Kidnapping/abduction" = "Abduction and kidnapping",
  "Robbery" = "Robbery", "Armed robbery" = "Robbery",
  "Unarmed robbery" = "Robbery",
  "Blackmail/other extortion" = "Blackmail and extortion",
  "Burglary" = "Unlawful entry with intent/burglary, break and enter",
  "Burglary - Involving the taking of property" = "Unlawful entry with intent/burglary, break and enter",
  "Burglary - Other" = "Unlawful entry with intent/burglary, break and enter",
  "Motor vehicle theft" = "Motor vehicle theft and related offences",
  "Other theft" = "Theft (except motor vehicles)"
)

victim_code_lookup <- function() {
  codes <- ozcrime::anzsoc_codes_2011
  divisions <- unique(data.frame(
    name = codes$division, code = substr(codes$code, 1, 2)
  ))
  subdivisions <- unique(data.frame(
    name = codes$subdivision, code = substr(codes$code, 1, 3)
  ))
  stopifnot(!anyDuplicated(divisions$name), !anyDuplicated(subdivisions$name))
  c(setNames(subdivisions$code, subdivisions$name),
    setNames(divisions$code, divisions$name))
}

read_victim_sheet <- function(path, sheet, sheet_number, lookup) {
  raw <- as.matrix(readxl::read_excel(
    path, sheet = sheet, col_names = FALSE, col_types = "text",
    .name_repair = "minimal"
  ))
  foot <- match("Footnotes", raw[, 1])
  stopifnot(!is.na(foot))
  indent <- sheet_indents(path, sheet_number - 7L, nrow(raw))
  footer <- raw[(foot + 1L):nrow(raw), 1]
  footer <- footer[!is.na(footer) & !grepl("^©", footer)]
  lead <- "^\\(([a-z]{1,2})\\)\\s*"
  ids <- sub(paste0(lead, ".*"), "\\1", footer[grepl(lead, footer)])
  definitions <- data.frame(
    id = ifelse(grepl(lead, footer), sub(paste0(lead, ".*"), "\\1", footer), NA_character_),
    text = trimws(sub(lead, "", footer)), stringsAsFactors = FALSE
  )
  markers <- function(x) {
    if (is.na(x) || !length(ids)) return(character())
    found <- regmatches(x, gregexpr("\\([a-z]{1,2}\\)", x))[[1]]
    intersect(gsub("[()]", "", found), ids)
  }
  clean <- function(x) {
    if (is.na(x)) return(NA_character_)
    if (!length(ids)) return(trimws(x))
    trimws(gsub(paste0("\\s*\\((", paste(ids, collapse = "|"), ")\\)"), "", x))
  }
  title <- clean(raw[2, 1])
  source <- paste0(raw[3, 1], " (", basename(path), ")")
  kind <- if (sheet_number %in% c(9, 10)) "annual_offence" else if (sheet_number == 15) "annual_time" else "cross_section"
  dimension <- switch(as.character(sheet_number),
    `9` = "detail", `10` = "detail", `11` = "age", `12` = "location",
    `13` = "weapon", `14` = "outcome", `15` = "time_to_report", `16` = "age")
  measure <- if (sheet_number == 9) "number" else if (sheet_number == 10) "rate" else NA_character_
  ncols <- ncol(raw)
  # Headers contain two measures in 11-15. Fill their merged measure labels.
  measure_header <- raw[4, ]
  for (j in seq_along(measure_header)) {
    if (j > 1L && is.na(measure_header[j])) measure_header[j] <- measure_header[j - 1L]
  }
  measure_name <- function(j) {
    if (!is.na(measure)) return(measure)
    h <- measure_header[j]
    if (is.na(h)) stop("Missing measure header: ", sheet, " column ", j)
    if (h == "Number") "number" else if (h == "Victimisation rate(a)") "rate" else if (h == "Proportion (%)") "proportion" else stop("Unknown measure: ", h)
  }
  records <- list()
  source_row <- integer()
  source_col <- integer()
  block_rows <- list()
  context <- list(state = NA_character_, offence = NA_character_, sex = NA_character_)
  parent <- rep(NA_character_, 3)
  for (r in 6:(foot - 1L)) {
    filled <- which(!is.na(raw[r, ]))
    if (!length(filled)) next
    label <- clean(raw[r, 1])
    if (length(filled) == 1L) {
      block <- clean(raw[r, filled])
      if (kind == "annual_offence" || kind == "annual_time") {
        if (filled == 2L && block %in% victim_states) {
          context$state <- block
          parent[] <- NA_character_
          if (kind == "annual_offence") context$offence <- NA_character_ else context$sex <- NA_character_
          block_rows[[as.character(r)]] <- "state"
        } else if (kind == "annual_time" && block %in% c("Males", "Females", "Persons")) {
          context$sex <- block
          parent[] <- NA_character_
          block_rows[[as.character(r)]] <- "sex"
        }
      } else if (filled == 2L && sheet_number != 16) {
        context$offence <- block
        context$sex <- NA_character_
        parent[] <- NA_character_
        block_rows[[as.character(r)]] <- "offence"
      } else if (sheet_number %in% c(11, 16) && block %in% c("Males", "Females", "Persons")) {
        context$sex <- block
        parent[] <- NA_character_
        block_rows[[as.character(r)]] <- "sex"
      }
      next
    }
    if (is.na(label)) next
    level <- indent[r]
    if (kind == "annual_offence") {
      if (level == 0L) context$offence <- label
      detail <- if (level == 0L) NA_character_ else label
    } else {
      parent[level + 1L] <- label
      if (level < 2L) parent[(level + 2L):3L] <- NA_character_
      detail <- label
    }
    for (j in 2:ncols) {
      value <- raw[r, j]
      if (is.na(value) || !nzchar(value)) next
      numeric_value <- suppressWarnings(as.numeric(value))
      if (is.na(numeric_value) && !value %in% c("np", "na")) {
        stop("Unexpected value in ", sheet, " cell ", r, ",", j, ": ", value)
      }
      state <- if (kind == "cross_section") victim_states[match(clean(raw[5, j]), state_short)] else context$state
      if (is.na(state)) stop("Unknown state in ", sheet, " column ", j)
      rec <- list(state = state)
      if (kind != "cross_section") rec$year <- as.integer(substr(clean(raw[5, j]), 1, 4))
      if (sheet_number %in% 9:14) rec$offence <- context$offence
      if (sheet_number %in% c(11, 15, 16)) rec$sex <- context$sex
      if (sheet_number == 9) rec$detail <- detail
      if (sheet_number == 10) rec$detail <- detail
      if (sheet_number %in% c(11, 12, 13, 14, 15, 16)) {
        rec[[dimension]] <- detail
        rec[[paste0("parent_", dimension)]] <- if (level > 0L) parent[level] else NA_character_
      }
      rec[[measure_name(j)]] <- numeric_value
      records[[length(records) + 1L]] <- rec
      source_row <- c(source_row, r)
      source_col <- c(source_col, j)
    }
  }
  data <- dplyr::bind_rows(records)
  if (sheet_number %in% 9:14) {
    categories <- data$offence
    if ("detail" %in% names(data)) {
      child <- !is.na(data$detail) & data$detail %in% names(offence_aliases)
      categories[child] <- data$detail[child]
    }
    mapped <- unname(offence_aliases[categories])
    data$anzsoc_code <- unname(lookup[mapped])
    if (any(is.na(data$anzsoc_code))) stop("Unmapped offences: ", toString(unique(data$offence[is.na(data$anzsoc_code)])))
  }
  data$state <- factor(data$state, levels = victim_states)
  if ("sex" %in% names(data)) data$sex <- factor(data$sex, levels = c("Males", "Females", "Persons"))
  keys <- setdiff(names(data), c("number", "rate", "proportion", "anzsoc_code"))
  # Paired measures occupy distinct columns for the same observation.
  data <- data |>
    dplyr::group_by(dplyr::across(dplyr::all_of(keys))) |>
    dplyr::summarise(
      dplyr::across(dplyr::any_of(c("number", "rate", "proportion")), \(x) if (all(is.na(x))) NA_real_ else x[!is.na(x)][1]),
      dplyr::across(dplyr::any_of("anzsoc_code"), \(x) x[1]),
      .groups = "drop"
    )
  # Rebuild source-to-tidy key mapping after combining the measure columns.
  original <- dplyr::bind_rows(records)
  key_string <- function(d) do.call(paste, c(lapply(d[keys], as.character), sep = "\r"))
  tidy_index <- match(key_string(original), key_string(data))
  stopifnot(!anyNA(tidy_index), !anyDuplicated(data[keys]))
  dimension_keys <- setdiff(keys, "anzsoc_code")
  note_rows <- list()
  add_note <- function(id, affected, column = NA_character_) {
    def <- definitions[is.na(definitions$id) == is.na(id) & (is.na(id) | definitions$id == id), , drop = FALSE]
    if (!nrow(def) || !length(affected)) return()
    hits <- unique(tidy_index[affected])
    # Conditions use all dimensions constant at the marker location. This
    # keeps repeated labels within different states, offences and sexes apart.
    vals <- data[hits, dimension_keys, drop = FALSE]
    constant <- vapply(vals, \(x) length(unique(x)) == 1L, logical(1))
    parts <- vapply(names(vals)[constant], function(k) {
      x <- vals[[k]][1]
      if (is.na(x)) sprintf("is.na(%s)", k) else if (is.numeric(x)) sprintf("%s == %s", k, x) else sprintf("%s == %s", k, encodeString(as.character(x), quote = '"'))
    }, character(1))
    condition <- if (length(parts)) paste(parts, collapse = " & ") else NA_character_
    scope <- if (is.na(condition) && is.na(column)) "table" else if (is.na(condition)) "column" else if (is.na(column)) "row" else "cell"
    for (text in def$text) note_rows[[length(note_rows) + 1L]] <<- data.frame(
      id = id, text = text, scope = scope, row = condition, column = column
    )
  }
  for (r in seq_len(foot - 1L)) for (j in seq_len(ncols)) {
    letters <- markers(raw[r, j])
    if (!length(letters)) next
    if (r == 2L) {
      for (id in letters) add_note(id, seq_along(records))
    } else if (r == 4L) {
      # A measure-group heading applies to all columns through the next group.
      end <- min(c(which(!is.na(raw[4, ]) & seq_len(ncols) > j), ncols + 1L)) - 1L
      for (id in letters) add_note(id, which(source_col >= j & source_col <= end), measure_name(j))
    } else if (r == 5L && j > 1L) {
      for (id in letters) add_note(id, which(source_col == j), if (kind == "cross_section") "state" else "year")
    } else if (r >= 6L) {
      block <- block_rows[[as.character(r)]]
      if (!is.null(block)) {
        # Block ends at the next block of the same or higher rank.
        ends <- as.integer(names(block_rows))
        rank <- c(state = 1L, offence = 1L, sex = if (kind == "annual_time") 2L else 2L)
        candidates <- ends[ends > r]
        later <- candidates[vapply(block_rows[as.character(candidates)], \(x) rank[[x]] <= rank[[block]], logical(1))]
        end <- if (length(later)) min(later) - 1L else foot - 1L
        affected <- which(source_row > r & source_row <= end)
        for (id in letters) add_note(id, affected)
      } else if (j == 1L) {
        affected <- which(source_row == r)
        for (id in letters) add_note(id, affected)
      } else {
        affected <- which(source_row == r & source_col == j)
        for (id in letters) add_note(id, affected, measure_name(j))
      }
    }
  }
  # Unmarked explanatory and symbol notes apply to the whole source table.
  for (i in which(is.na(definitions$id))) add_note(NA_character_, seq_along(records))
  # A lettered definition without a marker also applies to the whole table,
  # following read_crime_table() for the offenders data.
  used_ids <- if (length(note_rows)) unique(vapply(note_rows, `[[`, character(1), "id")) else character()
  for (id in setdiff(stats::na.omit(definitions$id), used_ids)) {
    for (text in definitions$text[definitions$id == id]) {
      note_rows[[length(note_rows) + 1L]] <- data.frame(
        id = id, text = text, scope = "table", row = NA_character_, column = NA_character_
      )
    }
  }
  notes <- if (length(note_rows)) dplyr::distinct(dplyr::bind_rows(note_rows)) else ozcrime:::empty_notes()
  if ("year" %in% names(data)) data <- dplyr::relocate(data, year, .before = state)
  if ("anzsoc_code" %in% names(data)) data <- dplyr::relocate(data, anzsoc_code, .before = offence)
  ozcrime::abs_table(data, title = title, source = source, notes = notes)
}

write_victims_states <- function(path = victims_states_file) {
  stopifnot(file.exists(path))
  lookup <- victim_code_lookup()
  victims_states <- setNames(lapply(9:16, function(i) {
    read_victim_sheet(path, paste("Table", i), i, lookup)
  }), paste("Table", 9:16))
  usethis::use_data(victims_states, overwrite = TRUE)
  invisible(victims_states)
}

if (sys.nframe() == 0L) write_victims_states()
