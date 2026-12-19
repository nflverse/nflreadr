test_that("join coalesce function works", {
  # two dataframes, some with missing variables (e.g. in `a`)
  x <- data.frame(
    id1 = c(NA_character_, letters[1:4]),
    a = c(1, NA, 3, NA, 5),
    b = 1:5 * 10
  )
  y <- data.frame(
    id2 = c(letters[3:11], NA_character_),
    a = -(1:10),
    c = 1:10 * 100
  )

  # Keys include NAs and trigger a warning
  expect_snapshot({
    left1 <- join_coalesce(x, y, by = c("id1" = "id2"))
    left2 <- join_coalesce(x, y, by.x = "id1", by.y = "id2")
    inner1 <- join_coalesce(x, y, by = c("id1" = "id2"), type = "inner")
    full1 <- join_coalesce(x, y, by = c("id1" = "id2"), type = "full")
  })

  expect_equal(left1, left2) # both join-by methods work the same
  expect_equal(sum(is.na(left1$a)), 1) # one NA on left join
  expect_equal(sum(is.na(full1$a)), 1) # one NA on full join
  expect_equal(sum(is.na(inner1$a)), 0) # no NAs on inner join
  expect_equal(nrow(left1), nrow(x)) # left join creates same length as x
  expect_equal(nrow(left2), nrow(x))
  expect_equal(nrow(inner1), 2) # two rows in common
  expect_equal(nrow(full1), 13) # 13 rows on full join
})

test_that("join_coalesce() never matches NA in any of several keys", {
  x <- data.frame(
    id = c("b", NA, "a", NA),
    season = c(1, 1, NA, 1),
    v = c(NA, 2, 3, 4)
  )
  y <- data.frame(
    id = c("a", NA, "b", NA),
    season = c(NA, 1, 1, 1),
    v = c(10, 20, 30, 40),
    w = 1:4
  )
  by <- c("id", "season")

  # repeated NA keys can't match, so they are not reported as duplicates
  expect_snapshot({
    left <- join_coalesce(x, y, by = by)
    inner <- join_coalesce(x, y, by = by, type = "inner")
    full <- join_coalesce(x, y, by = by, type = "full")
  })

  # sorted by key with NA last
  expect_equal(left$id, c("a", "b", NA, NA))
  expect_equal(left$v, c(3, 30, 2, 4))
  expect_equal(left$w, c(NA, 3, NA, NA))
  expect_equal(inner, data.frame(id = "b", season = 1, v = 30, w = 3L))
  expect_equal(nrow(full), 7)
})

test_that("join_coalesce() only excludes keys in `incomparables`", {
  x <- data.frame(id = c("a", "b", NA), v = 1:3)
  y <- data.frame(id = c("a", "b", NA), w = 4:6)

  suppressWarnings({
    match_all <- join_coalesce(x, y, by = "id", incomparables = NULL)
    exclude_a <- join_coalesce(x, y, by = "id", incomparables = "a")
  })

  expect_equal(match_all$w, 4:6)
  expect_equal(exclude_a$w, c(NA, 5, 6))
})

test_that("join_coalesce() fills shared columns that are all NA", {
  x <- data.frame(id = 1:2, v = NA)
  y <- data.frame(id = 1:2, v = c("a", "b"))
  expect_equal(join_coalesce(x, y, by = "id"), y)
  expect_equal(join_coalesce(y, x, by = "id"), y)
  expect_equal(join_coalesce(y, x[0, ], by = "id"), y)
})

# join_coalesce converted dates to integers because of the usage
# of ifelse in %c%. https://github.com/nflverse/nflreadr/issues/213
test_that("%c% keeps dates as dates", {
  d1 <- as.Date(c("1998-05-01", "1997-12-12", NA_character_))
  d2 <- as.Date(c("1995-01-31", NA_character_, "1997-12-12"))
  expect_identical(
    d1 %c% d2,
    as.Date(c("1998-05-01", "1997-12-12", "1997-12-12"))
  )
})
