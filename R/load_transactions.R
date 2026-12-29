#' Load Transactions
#'
#' @description Loads player transactions: signings, trades, waivers, reserve
#' list moves, terminations and others. Data available from 1990 onwards.
#'
#' The source lacks some transactions: reserve/future deals, activations from a
#' reserve list, releases from the practice squad and the non-football injury
#' and illness lists. So the data can't be used to rebuild a team's roster on a
#' given day. For draft picks in trades, see [`load_trades()`].
#'
#' @param seasons a numeric vector of seasons to return, data available since
#' 1990. Defaults to latest season available. If `TRUE`, returns all available
#' data. A season is the league year, which starts in March, so transactions in
#' January and February usually belong to the previous season. A new season is
#' available from March 15, even if the league year starts a few days earlier.
#' @param file_type One of `c("rds", "csv", "parquet")`. Can also be set globally with
#' `options(nflreadr.prefer)`
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({ # prevents cran errors
#'   load_transactions(2025)
#' })
#' }
#'
#' @return A tibble with one row per transaction.
#'
#' @seealso <https://nflverse.com/dictionary/#transactions> for a web version of the dictionary
#' @seealso [`dictionary_transactions`] for the data dictionary as bundled within the package
#' @seealso Issues with this data should be filed here: <https://github.com/nflverse/nflverse-data>
#'
#' @export
load_transactions <- function(
  seasons = most_recent_season(roster = TRUE),
  file_type = getOption("nflreadr.prefer", default = "rds")
) {
  if (isTRUE(seasons)) {
    seasons <- 1990:most_recent_season(roster = TRUE)
  }

  file_type <- rlang::arg_match0(file_type, c("rds", "csv", "parquet"))
  stopifnot(
    is.numeric(seasons),
    seasons >= 1990,
    seasons <= most_recent_season(roster = TRUE)
  )

  urls <- glue::glue(
    "https://github.com/nflverse/nflverse-data/releases/download/transactions/transactions_{seasons}.{file_type}"
  )

  out <- load_from_url(urls, seasons = seasons, nflverse = TRUE)

  return(out)
}
