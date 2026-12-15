test_that("load_espn_qbr", {
  skip_on_cran()
  skip_if_offline("github.com")

  qbr_default <- load_espn_qbr()
  qbr_weekly <- load_espn_qbr(seasons = TRUE, summary_type = "week")

  expect_s3_class(qbr_default, "nflverse_data")
  expect_s3_class(qbr_weekly, "nflverse_data")
  expect_all_equal(qbr_default$season, most_recent_season())
  expect_gt(nrow(qbr_weekly), 7500)
})
