# Download every spreadsheet in the Recorded Crime – Victims releases from 2018
# to 2025, into data-raw/victims/<year>/.
#
# readabs only finds the files of a catalogue's latest release, so the links
# are read from each release's own page, e.g.
# https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-victims/2018
# Files already downloaded are skipped, so rerunning only fetches what's
# missing.

library(httr2)
library(rvest)
library(dplyr)
library(purrr)
library(stringr)
library(fs)

victims_url <- "https://www.abs.gov.au/statistics/people/crime-and-justice/recorded-crime-victims"
victims_dir <- here::here("data-raw", "victims")
years <- 2018:2025

abs_request <- function(url) {
  request(url) |>
    req_retry(max_tries = 3)
}

# The .xls and .xlsx files linked from a release's page. The zip file of each
# release holds the same files, so it is skipped.
release_files <- function(year) {
  url <- abs_request(victims_url) |>
    req_url_path_append(year) |>
    req_perform() |>
    resp_body_html() |>
    html_elements("a") |>
    html_attr("href") |>
    str_subset(str_glue("/{year}/[^/]+\\.xlsx?$")) |>
    unique() |>
    url_absolute(victims_url)
  tibble(year, file = curl::curl_unescape(path_file(url)), url)
}

# Download to a temporary file first, so a failed download doesn't leave a
# partial file that a rerun would skip.
download_file <- function(url, path) {
  dir_create(path_dir(path))
  tmp <- file_temp(tmp_dir = path_dir(path), ext = path_ext(path))
  abs_request(url) |>
    req_perform(path = tmp)
  file_move(tmp, path)
}

victims_files <- map(years, release_files) |>
  list_rbind() |>
  mutate(path = path(victims_dir, year, file))

victims_files |>
  filter(!file_exists(path)) |>
  select(url, path) |>
  pwalk(download_file)
