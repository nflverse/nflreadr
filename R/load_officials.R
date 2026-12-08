#' Load Officials
#'
#' @description Loads data on which officials are assigned to oversee a specific game. Data available from 2001 onwards, extracted from the NFL's official game reports.
#'
#' @param seasons a numeric vector specifying what seasons to return, if `TRUE` returns all available data
#' @param file_type One of `c("rds", "csv", "parquet")`. Can also be set globally with
#' `options(nflreadr.prefer)`
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({ # prevents cran errors
#'   load_officials()
#' })
#' }
#'
#' @return A tibble with one row per game per official.
#'
#' @seealso <https://nflreadr.nflverse.com/articles/dictionary_officials.html> for a web version of the dictionary
#' @seealso [`dictionary_officials`] for the data dictionary as bundled within the package
#' @seealso Issues with this data should be filed here: <https://github.com/nflverse/nflreadr> and it will be triaged appropriately.
#'
#' @export
load_officials <- function(
  seasons = TRUE,
  file_type = getOption("nflreadr.prefer", default = "rds")
) {
  file_type <- rlang::arg_match0(file_type, c("rds", "csv", "parquet"))
  url <- glue::glue(
    "https://github.com/nflverse/nflverse-data/releases/download/officials/officials.{file_type}"
  )

  if (!isTRUE(seasons)) {
    stopifnot(
      is.numeric(seasons),
      all(seasons >= 2001),
      all(seasons <= nflreadr::most_recent_season())
    )
  }

  out <- load_from_url(url, seasons = seasons, nflverse = TRUE)
  return(out)
}
