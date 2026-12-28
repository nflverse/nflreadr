test_that("cleaning team abbreviations", {
  withr::local_options(nflreadr.verbose = TRUE)

  expected_warning <- "Abbreviations not found in `nflreadr::team_abbr_mapping`: PIE"

  x <- c(
    "PIE",
    "LAR",
    "PIT",
    "CRD",
    "OAK",
    "CLV",
    "PHO",
    "Niners",
    "49ers",
    "San Diego Chargers",
    "Oakland Raiders",
    "St Louis Rams",
    "AZ"
  )
  expect_warning(new_abbr <- clean_team_abbrs(x), regexp = expected_warning)
  expect_warning(
    old_abbr <- clean_team_abbrs(x, current_location = FALSE),
    regexp = expected_warning
  )
  expect_warning(
    new_abbr_drop <- clean_team_abbrs(x, keep_non_matches = FALSE),
    regexp = expected_warning
  )

  expect_equal(
    new_abbr,
    c(
      "PIE",
      "LA",
      "PIT",
      "ARI",
      "LV",
      "CLE",
      "ARI",
      "SF",
      "SF",
      "LAC",
      "LV",
      "LA",
      "ARI"
    )
  )
  expect_equal(
    new_abbr_drop,
    c(
      NA,
      "LA",
      "PIT",
      "ARI",
      "LV",
      "CLE",
      "ARI",
      "SF",
      "SF",
      "LAC",
      "LV",
      "LA",
      "ARI"
    )
  )
  expect_equal(
    old_abbr,
    c(
      "PIE",
      "LA",
      "PIT",
      "ARI",
      "OAK",
      "CLE",
      "ARI",
      "SF",
      "SF",
      "SD",
      "OAK",
      "STL",
      "ARI"
    )
  )
})

test_that("cleaning player names", {
  p <- c(
    "Trubisky,      Mitch",
    "Atwell, Chatarius",
    "Elliott, Zeke",
    "Elijah Moore",
    "A.J. Green",
    "Odell Beckham Jr.   ",
    "Odell Beckham Jr",
    "Steve Smith Sr",
    "Le\u2019Veon Bell",
    "Audric Estimé"
  )

  lower <- clean_player_names(
    p,
    lowercase = TRUE,
    use_name_database = TRUE,
    convert_lastfirst = TRUE
  )

  expect_equal(
    lower,
    c(
      "mitchell trubisky",
      "tutu atwell",
      "ezekiel elliott",
      "elijah moore",
      "aj green",
      "odell beckham",
      "odell beckham",
      "steve smith",
      "leveon bell",
      "audric estime"
    )
  )

  expect_equal(
    clean_player_names("Le\u2019Veon Bell", convert_to_ascii = FALSE),
    "LeVeon Bell"
  )

  otc <- c("Willie Gay, Jr.", "Jerry Rice, Jr.")

  otc_clean <- clean_player_names(otc, convert_lastfirst = FALSE)

  expect_equal(
    otc_clean,
    c("Willie Gay", "Jerry Rice")
  )
})

test_that("cleaning doesn't change the names in player_name_mapping before the lookup", {
  alt_names <- names(player_name_mapping)

  expect_equal(
    clean_player_names(alt_names, use_name_database = FALSE),
    alt_names
  )
})

test_that("cleaning repeated player names preserves order and missing values", {
  names <- c("Mitch Trubisky", NA, "A.J. Green", "Mitch Trubisky", NA)
  expect_identical(
    clean_player_names(names, lowercase = TRUE),
    c("mitchell trubisky", NA, "aj green", "mitchell trubisky", NA)
  )
})

test_that("all caps names with suffix are cleaned correctly", {
  p <- c("LENO JR., CHARLES")

  lower <- clean_player_names(
    p,
    lowercase = TRUE,
    use_name_database = TRUE,
    convert_lastfirst = TRUE
  )
  allcaps <- clean_player_names(
    p,
    lowercase = FALSE,
    use_name_database = TRUE,
    convert_lastfirst = TRUE
  )

  expect_equal(lower, c("charles leno"))
  expect_equal(allcaps, c("CHARLES LENO"))
})

test_that("cleaning home and away columns", {
  s <- data.frame(
    game_id = c("2020_20_TB_GB", "2020_20_BUF_KC", "2020_21_KC_TB"),
    game_type = c("CON", "CON", "SB"),
    home_team = c("GB", "KC", "TB"),
    home_score = c(26L, 38L, 31L),
    team_id_home = c("001", "002", "003"),
    away_team = c("TB", "BUF", "KC"),
    away_score = c(31L, 24L, 9L),
    team_id_away = c("003", "004", "002"),
    location = c("Home", "Home", "Neutral"),
    result = c(-5L, 14L, 22L),
    spread_line = c(3, 3, -3)
  )
  c <- clean_homeaway(s, invert = c("result", "spread_line"))

  expect_equal(nrow(c), nrow(s) * 2)
  expect_no_match(names(c), "^home_|_home$")
  expect_contains(c$location, "neutral")
  expect_identical(class(c), class(s))
})
