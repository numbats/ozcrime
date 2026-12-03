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
  expect_equal(nrow(show_notes(x)), 0L)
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
