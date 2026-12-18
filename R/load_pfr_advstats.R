#' Load Advanced Passing Stats from PFR
#'
#' @description Loads player level season stats provided by Pro Football Reference
#' starting with the 2019 season.
#'
#' @param seasons a numeric vector specifying what seasons to return, if `TRUE` returns all available data
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#'   load_pfr_passing()
#' }
#'
#' @return A tibble of season-level player statistics provided by Pro Football Reference.
#'
#' @seealso <https://nflverse.github.io/dictionary/#pfr_passing> for the web data dictionary
#' @seealso [`dictionary_pfr_passing`] for the data dictionary as bundled within the package
#' @seealso Issues with this data should be filed here: <https://github.com/nflverse/nflverse-pfr>
#'
#' @keywords internal
#' @export
load_pfr_passing <- function(seasons = TRUE) {
  cli::cli_warn(
    "`load_pfr_passing()` has been deprecated, please use `load_pfr_advstats(stat_type = 'pass', summary_level = 'season')`"
  )

  load_pfr_advstats(
    seasons = seasons,
    stat_type = "pass",
    summary_level = "season"
  )
}

#' Load Advanced Stats from PFR
#'
#' @description Loads advanced player stats provided by Pro Football Reference
#' (PFR), starting with the 2018 season, primarily to augment existing nflverse
#' data. `summary_level` chooses between two different datasets with different
#' columns: stats per game (the default) or stats per season. The season data
#' is not a sum of the weekly data. See the sections below.
#'
#' @param seasons a numeric vector specifying what seasons to return, if `TRUE` returns all available data
#' @param stat_type one of `"pass"` (default), `"rush"`, `"rec"` or `"def"`:
#' advanced passing, rushing, receiving or defensive stats
#' @param summary_level one of `"week"` (default) for one row per player and
#' game, or `"season"` for PFR's season stats. They come from different PFR
#' tables and have different columns, see the sections below.
#' @param file_type One of `c("rds", "csv", "parquet")`. Can also be set globally with
#' `options(nflreadr.prefer)`
#'
#' @section What each combination loads:
#'
#' The links show the PFR table behind each combination, with the 2025 season
#' and its opening game as examples.
#'
#' | `stat_type` | `summary_level = "week"` | `summary_level = "season"` |
#' |:---|:---|:---|
#' | `"pass"` | [Advanced passing of a game](https://www.pro-football-reference.com/boxscores/202509040phi.htm#all_passing_advanced) | [Advanced passing of a season](https://www.pro-football-reference.com/years/2025/passing_advanced.htm) |
#' | `"rush"` | [Advanced rushing of a game](https://www.pro-football-reference.com/boxscores/202509040phi.htm#all_rushing_advanced) | [Advanced rushing of a season](https://www.pro-football-reference.com/years/2025/rushing_advanced.htm) |
#' | `"rec"` | [Advanced receiving of a game](https://www.pro-football-reference.com/boxscores/202509040phi.htm#all_receiving_advanced) | [Advanced receiving of a season](https://www.pro-football-reference.com/years/2025/receiving_advanced.htm) |
#' | `"def"` | [Advanced defense of a game](https://www.pro-football-reference.com/boxscores/202509040phi.htm#all_defense_advanced) | [Advanced defense of a season](https://www.pro-football-reference.com/years/2025/defense_advanced.htm) |
#'
#' @section Weekly data:
#'
#' - One row per player and game, including the playoffs (see `game_type`).
#' - The player ID is `pfr_player_id`.
#' - Passing, rushing and receiving leave out many columns of the PFR table. Use
#'   [`load_player_stats()`] for basic stats like pass attempts, rushing yards or
#'   targets.
#'
#' @section Season data:
#'
#' - Regular season only.
#' - The player ID is `pfr_id`. Except for passing, most columns have PFR's
#'   short names, e.g. `ybc` for yards before contact (`"rush"`) or yards
#'   before catch (`"rec"`).
#' - Some stats are only available here, e.g. pocket time, run-pass options,
#'   play action and air yards for passing. Not every season has all of them.
#' - A player with several teams in a season has a row with the total, where
#'   the team (column `team` for passing, `tm` for the others) is `"2TM"` or
#'   `"3TM"`. From 2024 on, there is also a row for each of the teams, so sums
#'   over all rows count these players twice.
#' - Percentages in the passing data are on a scale of 0 to 100 (e.g.
#'   `drop_pct`). The other season data and the weekly data use 0 to 1.
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({ # prevents cran errors
#'   # passing stats per game
#'   load_pfr_advstats()
#'   # rushing stats per season
#'   load_pfr_advstats(stat_type = "rush", summary_level = "season")
#' })
#' }
#'
#' @return A tibble of player statistics provided by Pro Football Reference that supplements data in nflverse
#'
#' @seealso <https://nflverse.github.io/dictionary/#pfr_passing> for the web
#' data dictionary of the season level passing data. The other combinations
#' don't have a dictionary yet.
#' @seealso [`dictionary_pfr_passing`] for the data dictionary of the season
#' level passing data as bundled within the package
#' @seealso Issues with this data should be filed here: <https://github.com/nflverse/nflverse-pfr>
#'
#' @export
load_pfr_advstats <- function(
  seasons = most_recent_season(),
  stat_type = c("pass", "rush", "rec", "def"),
  summary_level = c("week", "season"),
  file_type = getOption("nflreadr.prefer", default = "rds")
) {
  if (isTRUE(seasons)) {
    seasons <- 2018:most_recent_season()
  }
  stopifnot(
    is.numeric(seasons),
    seasons >= 2018,
    seasons <= most_recent_season()
  )

  stat_type <- rlang::arg_match0(stat_type, c("pass", "rush", "rec", "def"))
  summary_level <- rlang::arg_match0(summary_level, c("week", "season"))
  file_type <- rlang::arg_match0(file_type, c("rds", "csv", "parquet"))

  switch(
    summary_level,
    "week" = .pfr_advstats_week(seasons, stat_type, file_type),
    "season" = .pfr_advstats_season(seasons, stat_type, file_type)
  )
}

.pfr_advstats_week <- function(seasons, stat_type, file_type) {
  urls <- paste0(
    "https://github.com/nflverse/nflverse-data/releases/download/pfr_advstats/advstats_week_",
    stat_type,
    "_",
    seasons,
    ".",
    file_type
  )

  out <- load_from_url(urls, seasons = seasons, nflverse = TRUE)
  return(out)
}

.pfr_advstats_season <- function(seasons, stat_type, file_type) {
  data_url <- paste0(
    "https://github.com/nflverse/nflverse-data/releases/download/pfr_advstats/advstats_season_",
    stat_type,
    ".",
    file_type
  )

  out <- load_from_url(data_url, seasons = seasons, nflverse = TRUE)
  return(out)
}
