test_that("Cache clearing works", {
  skip_on_cran()
  skip_if_offline("github.com")

  csv_from_url(
    "https://github.com/nflverse/nflverse-data/releases/download/draft_picks/draft_picks.csv"
  )

  expect(
    memoise::has_cache(csv_from_url)(
      "https://github.com/nflverse/nflverse-data/releases/download/draft_picks/draft_picks.csv"
    ),
    "Function was not memoised!"
  )

  expect_message(.clear_cache(), "nflreadr function cache cleared!")

  expect(
    !memoise::has_cache(csv_from_url)(
      "https://github.com/nflverse/nflverse-data/releases/download/draft_picks/draft_picks.csv"
    ),
    "Cache was not cleared!"
  )
})
