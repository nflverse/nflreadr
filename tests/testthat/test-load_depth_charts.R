test_that("load_depth_charts", {
  skip_on_cran()
  skip_if_offline("github.com")

  depth_charts <- load_depth_charts()
  depth_charts_years <- load_depth_charts(seasons = 2019:2020)

  expect_s3_class(depth_charts, "nflverse_data")
  expect_s3_class(depth_charts_years, "nflverse_data")
  expect_gt(nrow(depth_charts_years), 60000)
})

test_that("load_depth_charts(seasons = TRUE) requests every season", {
  local_mocked_bindings(load_from_url = \(url, ...) url)

  expect_all_seasons(load_depth_charts(seasons = TRUE), first = 2001)
})

test_that("load_depth_charts() requests the given file_type", {
  local_mocked_bindings(load_from_url = \(url, ...) url)

  expect_match(
    load_depth_charts(2020, file_type = "parquet"),
    "depth_charts_2020[.]parquet$"
  )
  expect_match(
    load_depth_charts(2020, file_type = "csv"),
    "depth_charts_2020[.]csv$"
  )
  expect_snapshot(load_depth_charts(2020, file_type = "xls"), error = TRUE)
})
