test_that("load_contracts", {
  skip_on_cran()
  skip_if_offline("github.com")

  contracts <- load_contracts()

  expect_s3_class(contracts, "nflverse_data")
  expect_gt(nrow(contracts), 20000)
})

test_that("load_contracts() doesn't accept csv", {
  expect_snapshot(load_contracts("csv"), error = TRUE)
  withr::local_options(nflreadr.prefer = "csv")
  expect_snapshot(load_contracts(), error = TRUE)
})
