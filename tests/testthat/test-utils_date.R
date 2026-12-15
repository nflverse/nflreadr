test_that("most_recent_season() switches at the season opener and March 15", {
  local_mocked_bindings(Sys.Date = \() as.Date("2025-09-02"))
  expect_equal(most_recent_season(), 2024)

  # 2025 Labor Day was Monday Sep 1, so the switch is on Wednesday Sep 3
  local_mocked_bindings(Sys.Date = \() as.Date("2025-09-03"))
  expect_equal(most_recent_season(), 2025)

  local_mocked_bindings(Sys.Date = \() as.Date("2025-03-14"))
  expect_equal(most_recent_season(roster = TRUE), 2024)

  local_mocked_bindings(Sys.Date = \() as.Date("2025-03-15"))
  expect_equal(most_recent_season(roster = TRUE), 2025)
})

test_that("get_current_week(use_date = TRUE) counts weeks from Thursday", {
  week_on <- function(date) {
    local_mocked_bindings(Sys.Date = \() as.Date(date))
    get_current_week(use_date = TRUE)
  }

  # 2025 week 1 started on Thursday Sep 4, week 15 on Thursday Dec 11
  expect_equal(week_on("2025-09-02"), 22)
  expect_equal(week_on("2025-09-03"), 1)
  expect_equal(week_on("2025-09-10"), 1)
  expect_equal(week_on("2025-09-11"), 2)
  expect_equal(week_on("2025-12-16"), 15)
  expect_equal(week_on("2026-07-01"), 22)
})

test_that("get_current_week() returns the first week with unplayed games", {
  local_mocked_bindings(
    Sys.Date = \() as.Date("2025-09-16"),
    load_schedules = \(...) {
      data.frame(
        season = c(2024, 2025, 2025, 2025, 2025),
        week = c(22, 1, 1, 2, 2),
        result = c(3, 7, -3, NA, NA)
      )
    }
  )
  expect_equal(get_current_week(), 2)
})

test_that("get_current_week() returns the last week once all games are played", {
  local_mocked_bindings(
    Sys.Date = \() as.Date("2026-07-01"),
    load_schedules = \(...) {
      data.frame(
        season = c(2025, 2025, 2025),
        week = c(1, 21, 22),
        result = c(7, -3, 10)
      )
    }
  )
  expect_equal(get_current_week(), 22)
})

test_that("get_current_week() works with the real schedules", {
  skip_on_cran()
  skip_if_offline("github.com")

  expect_in(get_current_week(), 1:22)
})
