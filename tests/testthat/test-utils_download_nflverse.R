test_that("nflverse_download downloads files", {
  skip_on_cran()
  skip_if_offline("github.com")

  temp_dir <- tempdir(check = TRUE)

  expect_error(
    expect_warning(
      nflverse_download(
        "asdf",
        folder_path = temp_dir,
        .token = Sys.getenv("NFLVERSE_GH_TOKEN", unset = gh::gh_token())
      ),
      "Could not find"
    ),
    "No matching releases"
  )

  nflverse_download(
    combine,
    "contracts",
    folder_path = temp_dir,
    file_type = "parquet",
    .token = Sys.getenv("NFLVERSE_GH_TOKEN", unset = gh::gh_token())
  )

  expect_true(
    length(list.files(temp_dir, recursive = TRUE)) >= 2
  )
})

test_that("nflverse_releases lists releases", {
  skip_on_cran()
  skip_if_offline("github.com")

  releases <- nflverse_releases(
    .token = Sys.getenv("NFLVERSE_GH_TOKEN", unset = gh::gh_token())
  )

  expect_true(is.data.frame(releases))
  expect_true(nrow(releases) >= 15)
  expect_true(all(c("pbp", "player_stats") %in% releases$release_name))
})
