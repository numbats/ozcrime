test_that("all state victims sheets are tidy abs_tables", {
  expect_named(victims_states, paste("Table", 9:16))
  expected_rows <- c(4224L, 1848L, 1224L, 1136L, 456L, 600L, 2880L, 264L)
  expect_identical(vapply(victims_states, nrow, integer(1)),
                   setNames(expected_rows, paste("Table", 9:16)))
  for (d in victims_states) {
    expect_true(S7::S7_inherits(d, abs_table))
    expect_true(all(!is.na(d$state)))
    n <- show_notes(d)
    expect_true(all(n$column[!is.na(n$column)] %in% names(d)))
    for (cond in n$row[!is.na(n$row)]) {
      expect_true(any(with(d, eval(str2lang(cond))) %in% TRUE), info = cond)
    }
  }
})

test_that("source values, missingness, hierarchy and codes survive", {
  counts <- victims_states[["Table 9"]]
  nsw_murder <- subset(counts, state == "New South Wales" & year == 1993 &
                        offence == "Homicide" & detail == "Murder")
  expect_equal(nsw_murder$number, 118)
  expect_equal(nsw_murder$anzsoc_code, "011")
  expect_equal(subset(counts, state == "New South Wales" & year == 1993 &
                        offence == "Assault")$number, NA_real_)
  expect_equal(subset(counts, state == "New South Wales" & year == 1993 &
                        offence == "Burglary" & is.na(detail))$anzsoc_code, "071")
  rates <- victims_states[["Table 10"]]
  expect_equal(subset(rates, state == "New South Wales" & year == 1993 &
                        offence == "Homicide" & detail == "Murder")$rate, 2)
  expect_equal(subset(victims_states[["Table 16"]],
                      state == "New South Wales" & sex == "Males" &
                        age == "0–9 years")$number, 1279)
  expect_equal(range(counts$year), c(1993L, 2025L))
  expect_equal(range(victims_states[["Table 15"]]$year), c(2014L, 2025L))
})

test_that("footnotes use tidy row conditions", {
  d <- victims_states[["Table 9"]]
  notes <- show_notes(d)
  expect_true(any(grepl("Australian Standard Offence Classification implemented", notes$text) &
                    grepl("year == 1999", notes$row, fixed = TRUE)))
  expect_true(any(grepl("not published", notes$text) & notes$scope == "table"))
  expect_true(any(notes$scope == "row" & grepl("state ==", notes$row, fixed = TRUE)))
  expect_true(any(grepl("Victoria may not always", notes$text) &
                    notes$scope == "table"))
})
