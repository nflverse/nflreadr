test_that("Cache clearing works", {
  skip_on_cran()
  skip_if_offline("github.com")

  url <- "https://github.com/nflverse/nflverse-data/releases/download/draft_picks/draft_picks.csv"
  csv_from_url(url)

  expect_true(memoise::has_cache(csv_from_url)(url))
  expect_message(.clear_cache(), "nflreadr function cache cleared!")
  expect_false(memoise::has_cache(csv_from_url)(url))
})
