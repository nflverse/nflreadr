test_that("load_pfr_passing", {
  skip_on_cran()
  skip_if_offline("github.com")

  expect_snapshot(passing <- load_pfr_passing())

  expect_s3_class(passing, "nflverse_data")
  expect_gt(nrow(passing), 200)
})

test_that("load_pfr_advstats", {
  skip_on_cran()
  skip_if_offline("github.com")

  expect_snapshot(load_pfr_advstats("2020"), error = TRUE)

  pass <- load_pfr_advstats(seasons = 2020, stat_type = "pass")
  rush <- load_pfr_advstats(seasons = 2019:2020, stat_type = "rush")
  def <- load_pfr_advstats(
    seasons = TRUE,
    stat_type = "def",
    summary_level = "season"
  )

  expect_s3_class(pass, "nflverse_data")
  expect_s3_class(rush, "nflverse_data")
  expect_s3_class(def, "nflverse_data")

  expect_gt(nrow(pass), 600)
  expect_gt(nrow(rush), 4000)
  expect_gt(nrow(def), 8000)
})

test_that("load_pfr_advstats(seasons = TRUE) requests every season", {
  local_mocked_bindings(load_from_url = \(url, ...) url)

  expect_all_seasons(
    load_pfr_advstats(seasons = TRUE, stat_type = "rush"),
    first = 2018
  )
})
