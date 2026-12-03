test_that("victims_state combines counts and published rates by offence", {
  x <- victims_state
  keys <- c("year", "state", "division", "subdivision")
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

  nsw_1993 <- subset(x, year == 1993 & state == "New South Wales")
  expect_equal(nsw_1993$number[nsw_1993$division == "Homicide" &
    is.na(nsw_1993$subdivision)], 206)
  expect_equal(nsw_1993$rate[nsw_1993$division == "Homicide" &
    is.na(nsw_1993$subdivision)], 3.4)
  expect_equal(nsw_1993$rate[nsw_1993$subdivision == "Murder" &
    !is.na(nsw_1993$subdivision)], 2.0)

  with_rates <- c("Homicide", "Assault", "Sexual assault", "Kidnapping/abduction")
  expect_true(all(is.na(x$rate[!x$division %in% with_rates])))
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
    notes$row == 'state == "Victoria" & division == "Burglary"', na.rm = TRUE))
  expect_true(any(notes$id == "ab" &
    notes$row == 'state == "Northern Territory" & division == "Burglary"',
    na.rm = TRUE))
  expect_false(any(grepl("^rate-n$", notes$id)))
  expect_equal(length(unique(notes$text[!is.na(notes$id) & notes$id == "p"])), 1L)

  homicide_note <- notes$row[!is.na(notes$id) & notes$id == "i" &
    notes$column == "number"][1]
  murder <- subset(x, state == "New South Wales" & subdivision == "Murder")
  expect_true(all(with(murder, eval(str2lang(homicide_note)))))

  printed <- capture.output(print(
    subset(x, year == 1999 & state == "New South Wales" & division == "Homicide"),
    show_notes = TRUE
  ))
  expect_true(any(grepl("rate\\(rate-a\\)", printed)))
  expect_true(any(grepl("\\(a\\)\\(i\\)", printed)))
  expect_true(any(grepl("Rate per 100,000 persons", printed, fixed = TRUE)))
})
