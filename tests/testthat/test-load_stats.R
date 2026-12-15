test_that("load_player_stats", {
  skip_on_cran()
  skip_if_offline("github.com")

  ps <- load_player_stats()
  ps_2020 <- load_player_stats(2020)
  ps_csv <- load_player_stats(2020, summary_level = "reg", file_type = "csv")
  ps_reg <- load_player_stats(2020, summary_level = "reg")
  ps_regpost <- load_player_stats(2020, summary_level = "reg+post")

  expect_s3_class(ps, "nflverse_data")
  expect_s3_class(ps_2020, "nflverse_data")
  expect_s3_class(ps_csv, "nflverse_data")
  expect_s3_class(ps_reg, "nflverse_data")
  expect_s3_class(ps_regpost, "nflverse_data")

  expect_gt(nrow(ps_2020), 17000)
  expect_gt(nrow(ps_csv), 1900)
  expect_gt(nrow(ps_reg), 1900)
  expect_gt(nrow(ps_regpost), 1900)
})

test_that("load_team_stats", {
  skip_on_cran()
  skip_if_offline("github.com")

  ts <- load_team_stats()
  ts_2020 <- load_team_stats(2020)
  ts_csv <- load_team_stats(2020, summary_level = "reg", file_type = "csv")
  ts_reg <- load_team_stats(2020, summary_level = "reg")
  ts_regpost <- load_team_stats(2020, summary_level = "reg+post")

  expect_s3_class(ts, "nflverse_data")
  expect_s3_class(ts_2020, "nflverse_data")
  expect_s3_class(ts_csv, "nflverse_data")
  expect_s3_class(ts_reg, "nflverse_data")
  expect_s3_class(ts_regpost, "nflverse_data")

  expect_gt(nrow(ts_2020), 500)
  expect_equal(nrow(ts_csv), 32)
  expect_equal(nrow(ts_reg), 32)
  expect_equal(nrow(ts_regpost), 32)
})

test_that("load_player_stats(seasons = TRUE) requests every season", {
  local_mocked_bindings(load_from_url = \(url, ...) url)

  expect_all_seasons(load_player_stats(seasons = TRUE), first = 1999)
  expect_all_seasons(load_team_stats(seasons = TRUE), first = 1999)
})
