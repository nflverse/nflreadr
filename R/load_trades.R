#' Load Trades
#'
#' This returns a table of historical trades as maintained by Lee Sharpe.
#'
#' @param seasons a numeric vector of seasons to return, default `TRUE` returns all available data.
#' @param file_type One of `c("rds", "csv", "parquet")`. Can also be set
#' globally with `options(nflreadr.prefer)`
#'
#' @return A tibble of game information for past and/or future games.
#'
#' @seealso <https://nflreadr.nflverse.com/articles/dictionary_trades.html> for a web version of the dictionary
#' @seealso [`dictionary_trades`] for the data dictionary as bundled within the package
#' @seealso Issues with this data should be filed here: <https://github.com/nflverse/nfldata>
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({ # prevents cran errors
#'   load_trades(2020)
#' })
#' }
#'
#' @export
load_trades <- function(
  seasons = TRUE,
  file_type = getOption("nflreadr.prefer", default = "rds")
) {
  file_type <- rlang::arg_match0(file_type, c("rds", "csv", "parquet"))
  if (!isTRUE(seasons)) {
    stopifnot(is.numeric(seasons))
  }
  url <- glue::glue(
    "https://github.com/nflverse/nflverse-data/releases/download/trades/trades.{file_type}"
  )

  out <- load_from_url(
    url,
    seasons = seasons,
    nflverse = TRUE,
    nflverse_type = "trades (via PFR / Lee Sharpe)"
  )

  return(out)
}
