test_that("from_url fails nicely", {
  skip_on_cran()
  skip_if_offline("github.com")
  withr::local_options(nflreadr.retry_max_tries = 1)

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
  withr::local_options(nflreadr.retry_max_tries = 1)
  dir <- normalizePath(withr::local_tempdir(), winslash = "/")
  writeLines("not parquet", file.path(dir, "broken.parquet"))
  # Windows paths need a third slash: file:///C:/...
  base_url <- paste0("file://", if (!startsWith(dir, "/")) "/", dir)
  file_url <- \(file) paste0(base_url, "/", file)

  expect_warning(
    raw <- raw_from_url(file_url("missing.rds")),
    class = "nflreadr_download_warning"
  )
  expect_warning(
    missing <- parquet_from_url(file_url("missing.parquet")),
    class = "nflreadr_download_warning"
  )
  expect_warning(
    broken <- parquet_from_url(file_url("broken.parquet")),
    "Failed to parse file"
  )
  expect_s3_class(raw, "try-error")
  expect_s3_class(missing, "data.table")
  expect_equal(nrow(missing), 0)
  expect_s3_class(broken, "data.table")
  expect_equal(nrow(broken), 0)
})

test_that("fetch_url() retries transient failures", {
  downloads <- local_fake_downloads(list(
    fake_response(503),
    fake_response(429, "Retry-After: 7"),
    fake_response(200)
  ))
  resp <- suppressMessages(fetch_url("https://example.com/retry.rds"))
  expect_equal(resp$status_code, 200)
  expect_equal(downloads$calls, 3)
  expect_gte(downloads$delays[1], 1)
  expect_lte(downloads$delays[1], 2)
  expect_equal(downloads$delays[2], 7)
})

test_that("fetch_url() gives up after the last try or a permanent failure", {
  withr::local_options(nflreadr.retry_max_tries = 3)
  withr::local_seed(1)
  downloads <- local_fake_downloads(list(fake_response(404)))
  expect_snapshot(fetch_url("https://example.com/missing.rds"), error = TRUE)
  expect_equal(downloads$calls, 3)

  downloads <- local_fake_downloads(list(fake_response(403)))
  expect_error(
    fetch_url("https://example.com/forbidden.rds"),
    class = "nflreadr_download_error"
  )
  expect_equal(downloads$calls, 1)
})

test_that("download failures warn or error and are not cached", {
  withr::local_options(nflreadr.retry_max_tries = 1)
  url <- paste0("https://example.com/", basename(tempfile()), ".rds")
  downloads <- local_fake_downloads(list(function(path) {
    writeLines("Service Unavailable", path)
    fake_response(503)
  }))
  expect_snapshot(
    failed <- rds_from_url(url),
    transform = \(lines) sub(basename(url), "random.rds", lines, fixed = TRUE)
  )
  expect_equal(nrow(failed), 0)
  expect_equal(file.exists(downloads$path), FALSE)

  withr::local_options(nflreadr.download_failure = "error")
  expect_error(rds_from_url(url), class = "nflreadr_download_error")

  local_fake_downloads(list(function(path) {
    saveRDS(data.frame(x = 1:2), path)
    fake_response(200)
  }))
  expect_equal(nrow(rds_from_url(url)), 2)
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
