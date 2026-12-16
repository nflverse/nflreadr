test_that("from_url fails nicely", {
  skip_on_cran()
  skip_if_offline("github.com")

  expect_warning(
    rds_from_url(
      "https://github.com/nflverse/nfldata/blob/master/data/games.rds"
    ),
    regexp = "Failed to readRDS"
  )

  expect_warning(
    raw_from_url("https://github.com/nflverse/nfl/blob/master/data/games.rd"),
    regexp = "HTTP error"
  )

  expect_error(
    qs_from_url(
      "https://github.com/nflverse/nfldata/raw/master/data/games.rds"
    ),
    regexp = "deprecated in nflreadr 1.6.0"
  )
})

test_that("raw_from_url() and parquet_from_url() warn on failure", {
  skip_if_not_installed("arrow")
  dir <- normalizePath(withr::local_tempdir(), winslash = "/")
  writeLines("not parquet", file.path(dir, "broken.parquet"))
  # Windows paths need a third slash: file:///C:/...
  base_url <- paste0("file://", if (!startsWith(dir, "/")) "/", dir)
  file_url <- \(file) paste0(base_url, "/", file)
  hide_dir <- \(lines) gsub(base_url, "file://<tempdir>", lines, fixed = TRUE)

  expect_snapshot(
    {
      raw <- raw_from_url(file_url("missing.rds"))
      missing <- parquet_from_url(file_url("missing.parquet"))
      broken <- parquet_from_url(file_url("broken.parquet"))
    },
    transform = hide_dir
  )
  expect_s3_class(raw, "try-error")
  expect_s3_class(missing, "data.table")
  expect_equal(nrow(missing), 0)
  expect_s3_class(broken, "data.table")
  expect_equal(nrow(broken), 0)
})

test_that("cache_message() informs only if both options allow it", {
  withr::local_options(
    nflreadr.verbose = TRUE,
    nflreadr.cache_warning = TRUE,
    rlib_message_verbosity = "verbose"
  )
  expect_snapshot(cache_message())

  withr::local_options(nflreadr.cache_warning = FALSE)
  expect_no_message(cache_message())
})
