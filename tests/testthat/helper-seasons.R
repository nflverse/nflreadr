# Checks that a loader called with `seasons = TRUE` requests one file per
# season, from `first` to a recent season. Use it with `load_from_url()` mocked
# to return its urls, so nothing is downloaded.
expect_all_seasons <- function(urls, first) {
  seasons <- as.integer(
    regmatches(urls, regexpr("\\d{4}(?=\\.\\w+$)", urls, perl = TRUE))
  )
  expect_length(seasons, length(urls))
  expect_equal(seasons, first:max(seasons))
  expect_gte(max(seasons), 2025)
}
