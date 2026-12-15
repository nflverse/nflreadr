test_that("load_officials", {
  skip_on_cran()
  skip_if_offline("github.com")

  officials <- load_officials()

  expect_s3_class(officials, "nflverse_data")
  expect_gt(nrow(officials), 10000)
  expect_equal(unique(load_officials(2001)$season), 2001)
})
