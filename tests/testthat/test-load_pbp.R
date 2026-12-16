test_that("load_pbp", {
  skip_on_cran()
  skip_if_offline("github.com")

  pbp <- load_pbp()
  pbp_years <- load_pbp(2019:2020)

  expect_s3_class(pbp, "nflverse_data")
  expect_s3_class(pbp_years, "nflverse_data")

  expect_in(pbp$season, most_recent_season())
  expect_setequal(pbp_years$season, 2019:2020)
  expect_gt(nrow(pbp_years), 90000)
})

test_that("load_pbp(seasons = TRUE) requests every season", {
  local_mocked_bindings(load_from_url = \(url, ...) url)

  expect_all_seasons(load_pbp(seasons = TRUE), first = 1999)
})
