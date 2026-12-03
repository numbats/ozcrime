test_that("victims_state combines counts and published rates by offence", {
  x <- victims_state
  keys <- c("year", "state", "division", "offence", "subdivision")
  expect_named(x, c(keys, "number", "rate"))
  expect_s3_class(x, "tbl_df")
  expect_true(S7::S7_inherits(x, abs_table))
  expect_identical(
    x@title,
    "Tables 9-10 Victims and victimisation rates, Selected offences by states and territories, 1993–2025"
  )
  expect_match(x@source, "Recorded Crime – Victims, 2025", fixed = TRUE)
  expect_gt(nrow(show_notes(x)), 0L)
  expect_identical(capture.output(print(x))[1], x@title)
  expect_equal(nrow(x), 4224L)
  expect_identical(sort(unique(x$year)), 1993:2025)
  expect_equal(length(unique(x$state)), 8L)
  expect_identical(anyDuplicated(x[keys]), 0L)
  categories <- unique(x[c("offence", "division")])
  expect_identical(unname(categories$offence), c(
    "Homicide", "Assault", "Sexual assault", "Kidnapping/abduction",
    "Robbery", "Blackmail/other extortion", "Burglary",
    "Motor vehicle theft", "Other theft"
  ))
  expect_identical(unname(categories$division),
    c("01", "02", "03", "04", "05", "05", "06", "07", "07"))

  nsw_1993 <- subset(x, year == 1993 & state == "New South Wales")
  expect_equal(nsw_1993$number[nsw_1993$offence == "Homicide" &
    is.na(nsw_1993$subdivision)], 206)
  expect_equal(nsw_1993$rate[nsw_1993$offence == "Homicide" &
    is.na(nsw_1993$subdivision)], 3.4)
  expect_equal(nsw_1993$rate[nsw_1993$subdivision == "Murder" &
    !is.na(nsw_1993$subdivision)], 2.0)

  with_rates <- c("Homicide", "Assault", "Sexual assault", "Kidnapping/abduction")
  expect_true(all(is.na(x$rate[!x$offence %in% with_rates])))
  expect_equal(sum(!is.na(x$rate)), 1769L)
})

test_that("victims_state retains and locates notes from both ABS tables", {
  x <- victims_state
  notes <- show_notes(x)
  expect_named(notes, c("id", "text", "scope", "row", "column"))
  expect_setequal(unique(na.omit(notes$id)), c(letters, "aa", "ab", "rate-a"))
  expect_equal(length(unique(notes$text[is.na(notes$id)])), 3L)
  expect_true(all(notes$column[!is.na(notes$column)] %in% names(x)))
  for (condition in notes$row[!is.na(notes$row)]) {
    hits <- with(x, eval(str2lang(condition)))
    expect_true(is.logical(hits) && length(hits) == nrow(x) && any(hits),
      label = condition)
  }

  expect_true(any(notes$id == "a" & notes$row == "year == 1999", na.rm = TRUE))
  expect_true(any(notes$id == "rate-a" & notes$column == "rate", na.rm = TRUE))
  expect_true(any(notes$id == "r" &
    notes$row == 'state == "Victoria" & offence == "Burglary"', na.rm = TRUE))
  expect_true(any(notes$id == "ab" &
    notes$row == 'state == "Northern Territory" & offence == "Burglary"',
    na.rm = TRUE))
  expect_false(any(grepl("^rate-n$", notes$id)))
  expect_equal(length(unique(notes$text[!is.na(notes$id) & notes$id == "p"])), 1L)

  homicide_note <- notes$row[!is.na(notes$id) & notes$id == "i" &
    notes$column == "number"][1]
  murder <- subset(x, state == "New South Wales" & subdivision == "Murder")
  expect_true(all(with(murder, eval(str2lang(homicide_note)))))

  printed <- capture.output(print(
    dplyr::select(subset(x,
      year == 1999 & state == "New South Wales" & offence == "Homicide"
    ), year, state, offence, number, rate),
    show_notes = TRUE
  ))
  expect_true(any(grepl("rate\\(rate-a\\)", printed)))
  expect_true(any(grepl("\\(a\\)\\(i\\)", printed)))
  expect_true(any(grepl("Rate per 100,000 persons", printed, fixed = TRUE)))
})

test_that("victims_state keeps its class and notes after tibble operations", {
  x <- victims_state
  for (result in list(
    dplyr::filter(x, year == 2025),
    dplyr::select(x, year, state, division, number),
    x[1, ]
  )) {
    expect_true(S7::S7_inherits(result, abs_table))
    expect_identical(result@title, x@title)
    expect_identical(show_notes(result), show_notes(x))
  }
})

test_that("printing victims_state places year and offence markers on the right rows", {
  x <- dplyr::filter(victims_state,
    state == "New South Wales", offence == "Homicide",
    is.na(subdivision), year %in% c(1998L, 1999L)
  ) |>
    dplyr::select(year, state, offence, number, rate)
  plain <- capture.output(print(x, width = Inf))
  expect_identical(plain[1], x@title)
  expect_false(any(grepl("rate\\(rate-a\\)|\\(a\\)|\\(i\\)|np = not published", plain)))

  annotated <- capture.output(print(x, show_notes = TRUE, width = Inf))
  row_1998 <- grep("^1\\s+1998 ", annotated, value = TRUE)
  row_1999 <- grep("^2\\s+1999 ", annotated, value = TRUE)
  expect_length(row_1998, 1L)
  expect_length(row_1999, 1L)
  expect_match(row_1998, "(i)", fixed = TRUE)
  expect_no_match(row_1998, "(a)", fixed = TRUE)
  expect_match(row_1999, "(a)(i)", fixed = TRUE)
  expect_true(any(grepl("rate(rate-a)", annotated, fixed = TRUE)))
  expect_equal(sum(grepl("^\\(i\\) Homicide excludes", annotated)), 1L)

  count_only <- capture.output(print(
    dplyr::select(x, year, state, offence, number),
    show_notes = TRUE, width = Inf
  ))
  expect_false(any(grepl("rate(rate-a)", count_only, fixed = TRUE)))
  expect_match(grep("^2\\s+1999 ", count_only, value = TRUE), "(a)(i)", fixed = TRUE)
})

test_that("printing victims_state respects state, subdivision and measure scope", {
  burglary <- dplyr::filter(victims_state,
    year == 2025L, offence == "Burglary", is.na(subdivision),
    state %in% c("New South Wales", "Victoria")
  ) |>
    dplyr::select(year, state, offence, number, rate)
  out <- capture.output(print(burglary, show_notes = TRUE, width = Inf))
  nsw <- grep("^1\\s+2025 New South Wales", out, value = TRUE)
  victoria <- grep("^2\\s+2025 Victoria", out, value = TRUE)
  expect_length(nsw, 1L)
  expect_length(victoria, 1L)
  expect_no_match(nsw, "(r)", fixed = TRUE)
  expect_match(victoria, "(r)", fixed = TRUE)

  # Table 10 has no burglary rows. Its year and state markers cannot apply
  # after the count and rate tables are joined.
  rate_only <- dplyr::select(dplyr::filter(burglary,
    state == "Victoria"), year, state, rate)
  rate_out <- capture.output(print(rate_only, show_notes = TRUE, width = Inf))
  expect_true(any(grepl("rate(rate-a)", rate_out, fixed = TRUE)))
  expect_false(any(grepl("notes", rate_out[1:5], fixed = TRUE)))
  expect_false(grepl("\\([a-z]+\\)", grep("^1\\s+2025", rate_out, value = TRUE)))

  nt <- dplyr::select(dplyr::filter(victims_state,
    year == 2025L, state == "Northern Territory", offence == "Burglary"
  ), year, state, offence, subdivision, number)
  nt_out <- local({
    old_options <- options(width = 120)
    on.exit(options(old_options))
    capture.output(print(nt, show_notes = TRUE))
  })
  nt_rows <- grep("^[1-3]\\s+2025", nt_out, value = TRUE)
  expect_length(nt_rows, 3L)
  expect_true(all(grepl("(ab)", nt_rows, fixed = TRUE)))
})
