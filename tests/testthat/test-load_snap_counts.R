test_that("load_snap_counts", {
  skip_on_cran()
  skip_if_offline("github.com")

  expect_snapshot(load_snap_counts("2020"), error = TRUE)

  counts <- load_snap_counts(2020)

  expect_s3_class(counts, "nflverse_data")
  expect_gt(nrow(counts), 20000)
})
