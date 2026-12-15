test_that("nflverse_download downloads files", {
  skip_on_cran()
  skip_if_offline("github.com")

  temp_dir <- withr::local_tempdir()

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

  expect_setequal(
    list.files(temp_dir, recursive = TRUE),
    c("combine/combine.parquet", "contracts/historical_contracts.parquet")
  )
})

test_that("nflverse_releases() summarises the assets of each release", {
  skip_if_not_installed("piggyback")
  skip_if_not_installed("gh")

  local_mocked_bindings(
    nflverse_pb_releases = \(...) {
      data.frame(
        tag_name = c("pbp", "players"),
        release_body = c("Play by play \r\n\r\ndata\r\n", "Player data")
      )
    },
    nflverse_pb_list = \(...) {
      data.frame(
        file_name = c(
          "play_by_play_2023.rds",
          "play_by_play_2024.rds",
          "play_by_play_2024.parquet",
          "play_by_play_2024.csv.gz",
          "players.csv",
          "players.zip"
        ),
        timestamp = as.POSIXct(
          c(
            "2024-01-01 12:00",
            "2024-06-01 12:00",
            "2024-03-01 12:00",
            "2024-02-01 12:00",
            "2024-08-01 12:00",
            "2024-09-01 12:00"
          ),
          tz = "UTC"
        ),
        tag = c(rep("pbp", 4), rep("players", 2))
      )
    }
  )

  releases <- nflverse_releases(.token = "")

  expect_s3_class(releases, "nflverse_data")
  expect_equal(
    releases,
    data.frame(
      release_name = c("players", "pbp"),
      release_description = c("Player data", "Play by play data"),
      timestamp = c("2024-09-01 08:00:00 EDT", "2024-06-01 08:00:00 EDT"),
      rds = c(0L, 2L),
      parquet = c(0L, 1L),
      csv = c(1L, 0L),
      csv_gz = c(0L, 1L),
      zip = c(1L, 0L)
    ),
    ignore_attr = TRUE
  )
})
