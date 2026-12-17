test_that("load_trades", {
  skip_on_cran()
  skip_if_offline("github.com")

  trades <- load_trades()
  trades_2020 <- load_trades(seasons = 2020)

  expect_s3_class(trades, "nflverse_data")
  expect_s3_class(trades_2020, "nflverse_data")

  expect_gt(nrow(trades), 3000)
  expect_lte(nrow(trades_2020), 215)

  trades_2020_parquet <- load_trades(seasons = 2020, file_type = "parquet")
  expect_identical(nrow(trades_2020_parquet), nrow(trades_2020))

  expect_snapshot(load_trades("2020"), error = TRUE)
})
