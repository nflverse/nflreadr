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

test_that("nflverse_download() warns that arrow can't read hive rds files", {
  skip_if_not_installed("piggyback")
  skip_if_not_installed("gh")

  local_mocked_bindings(
    nflverse_pb_releases = \(...) data.frame(tag_name = character())
  )

  expect_snapshot(
    error = TRUE,
    nflverse_download(pbp, file_type = "rds", use_hive = TRUE, .token = "")
  )
})

test_that("nflverse_hive_paths() partitions each dataset by season", {
  download_list <- data.table::data.table(
    file_name = c(
      "play_by_play_2023.parquet",
      "play_by_play_2024.parquet",
      "advstats_week_def_2024.parquet",
      "advstats_week_pass_2024.parquet",
      "advstats_week_pass.parquet",
      "advstats_season_pass.parquet",
      "ngs_2024_passing.parquet",
      "ngs_receiving.parquet",
      "officials.parquet"
    ),
    tag = c(
      "pbp",
      "pbp",
      rep("pfr_advstats", 4),
      rep("nextgen_stats", 2),
      "officials"
    )
  )
  download_list$path <- file.path("dl", download_list$tag)

  hive <- nflverse_hive_paths(download_list)

  expect_equal(
    hive$path,
    c(
      "dl/pbp/season=2023",
      "dl/pbp/season=2024",
      "dl/pfr_advstats/advstats_week_def/season=2024",
      "dl/pfr_advstats/advstats_week_pass/season=2024",
      "dl/pfr_advstats/advstats_season_pass",
      "dl/nextgen_stats/ngs_passing/season=2024",
      "dl/nextgen_stats/ngs_receiving",
      "dl/officials"
    )
  )
  expect_equal(hive$file_name, download_list$file_name[-5])
})
