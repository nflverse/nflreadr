#' Load Depth Charts
#'
#' @description Loads NFL team depth charts back to 2001. The data source
#' changed after the 2024 season, so the columns differ: through 2024, depth
#' charts are assigned to a `week`. Starting in 2025, each update has a
#' timestamp in `dt` instead, and most other columns have different names.
#'
#' @param seasons a numeric vector specifying what seasons to return, if `TRUE` returns all available data. Defaults to latest season with available rosters.
#' @param file_type One of `c("rds", "csv", "parquet")`. Can also be set globally with
#' `options(nflreadr.prefer)`
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({ # prevents cran errors
#'   load_depth_charts(2020)
#' })
#' }
#'
#' @seealso <https://nflverse.com/dictionary/#depth_charts> for a web version of the dictionary
#' @seealso [`dictionary_depth_charts`] for the data dictionary as bundled within the package
#' @seealso Issues with this data should be filed here: <https://github.com/nflverse/nflverse-data>
#'
#' @return A tibble of depth charts for each team.
#' @export
load_depth_charts <- function(
  seasons = most_recent_season(roster = TRUE),
  file_type = getOption("nflreadr.prefer", default = "rds")
) {
  file_type <- rlang::arg_match0(file_type, c("rds", "csv", "parquet"))

  if (isTRUE(seasons)) {
    seasons <- 2001:most_recent_season(roster = TRUE)
  }
  stopifnot(
    is.numeric(seasons),
    seasons >= 2001,
    seasons <= most_recent_season(roster = TRUE)
  )

  urls <- glue::glue(
    "https://github.com/nflverse/nflverse-data/releases/download/depth_charts/depth_charts_{seasons}.{file_type}"
  )
  out <- load_from_url(urls, seasons = seasons, nflverse = TRUE)
  return(out)
}
