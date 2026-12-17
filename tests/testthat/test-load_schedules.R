test_that("load_schedules", {
  skip_on_cran()
  skip_if_offline("github.com")

  schedules <- load_schedules()

  expect_s3_class(schedules, "nflverse_data")

  expect_gt(nrow(schedules), 6000)

  valid_roof_values <- c(
    "closed",
    "dome",
    "outdoors",
    "open",
    "retractable",
    NA_character_
  )
  expect_in(schedules$roof, valid_roof_values)

  expect_snapshot(load_schedules("2020"), error = TRUE)

  sched_2020 <- load_schedules(2020)

  expect_s3_class(schedules, "nflverse_data")

  expect_lte(nrow(sched_2020), 269)

  sched_parquet <- load_schedules(2020, file_type = "parquet")
  expect_identical(nrow(sched_parquet), nrow(sched_2020))
  expect_snapshot(load_schedules(2020, file_type = "qs"), error = TRUE)
})
