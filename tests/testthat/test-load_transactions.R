test_that("load_transactions", {
  skip_on_cran()
  skip_if_offline("github.com")

  transactions <- load_transactions()
  transactions_years <- load_transactions(seasons = c(1990, 2025))

  expect_s3_class(transactions, "nflverse_data")
  expect_s3_class(transactions_years, "nflverse_data")
  expect_setequal(transactions_years$season, c(1990, 2025))
  expect_gt(nrow(transactions_years), 8000)
  expect_named(transactions_years, dictionary_transactions$field)
})

test_that("load_transactions(seasons = TRUE) requests every season", {
  local_mocked_bindings(load_from_url = \(url, ...) url)

  expect_all_seasons(load_transactions(seasons = TRUE), first = 1990)
})
