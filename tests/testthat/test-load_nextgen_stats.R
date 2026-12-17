test_that("load_ngs", {
  skip_on_cran()
  skip_if_offline("github.com")

  ngs_passing <- load_nextgen_stats()
  ngs_receiving <- load_nextgen_stats(
    seasons = 2019:2020,
    stat_type = "receiving",
    file_type = "parquet"
  )
  ngs_rushing <- load_nextgen_stats(
    seasons = 2020,
    stat_type = "rushing",
    file_type = "csv"
  )

  expect_s3_class(ngs_passing, "nflverse_data")
  expect_s3_class(ngs_receiving, "nflverse_data")
  expect_s3_class(ngs_rushing, "nflverse_data")

  expect_gt(nrow(ngs_passing), 6000)
  expect_equal(min(ngs_passing$season), 2016)
  expect_setequal(ngs_receiving$season, 2019:2020)
  expect_gt(nrow(ngs_receiving), 1500)
  expect_gt(nrow(ngs_rushing), 500)
})
