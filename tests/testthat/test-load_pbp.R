test_that("load_pbp", {
  skip_on_cran()
  skip_if_offline("github.com")

  pbp <- load_pbp()
  pbp_years <- load_pbp(2019:2020)

  expect_s3_class(pbp, "nflverse_data")
  expect_s3_class(pbp_years, "nflverse_data")

  expect_all_equal(pbp$season, most_recent_season())
  expect_setequal(pbp_years$season, 2019:2020)
  expect_gt(nrow(pbp_years), 90000)
})
