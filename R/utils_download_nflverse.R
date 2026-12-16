#' Bulk download utilities via piggyback
#'
#' This function downloads or updates data from the nflverse-data repository releases,
#' creating subfolders that match the release structure.
#'
#' @param ... releases to download, provided in either unquoted or character format
#' (i.e. pbp or "pbp" are both fine). Available release names can be listed with
#' [`nflverse_releases()`]
#' @param folder_path a folder in which subfolders will be created for each release -
#' defaults to path specified in `options(nflreadr.download_path)` or "." (the current working directory)
#' @param file_type one of `c("rds","parquet", "csv")` -
#' defaults to file type specified in `options(nflreadr.prefer)` or "rds"
#' @param use_hive whether to create hive-style partition folders for each
#'   season, e.g. `"pbp/season=2021/play_by_play_2021.parquet"`, so that a
#'   dataset can be read with `arrow::open_dataset()`. See Details.
#' @param .token a GitHub API token, `"default"` uses `gh::gh_token()`
#'
#' @details
#' With `use_hive = TRUE`, files of one season go to a `season=<season>`
#' folder. Releases that hold more than one dataset, e.g. `pfr_advstats`,
#' get a folder per dataset, e.g.
#' `"pfr_advstats/advstats_week_def/season=2021/advstats_week_def_2021.parquet"`.
#' Each dataset folder can then be read with
#' `arrow::open_dataset("pfr_advstats/advstats_week_def")`, and a release
#' with one dataset with `arrow::open_dataset("pbp")`.
#'
#' Files that combine all seasons of a dataset are skipped, because
#' `arrow::open_dataset()` would read their rows twice. Use `use_hive = FALSE`
#' to download them. Files of datasets without season files are downloaded to
#' the release folder or, in a release with more than one dataset, to their
#' dataset folder. Releases without season files are not partitioned.
#'
#' Downloads don't remove files that are already in `folder_path`. Use a new
#' or empty `folder_path` if it holds files of another layout, e.g. from an
#' older version of nflreadr, or `arrow::open_dataset()` reads them too.
#'
#' `arrow::open_dataset()` can't read rds files, so use `use_hive = TRUE` with
#' `file_type = "parquet"` or `"csv"`.
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({
#'   ## could also set options like
#'   # options(nflreadr.download_path = tempdir(), nflreadr.prefer = "parquet")
#'
#'   nflverse_download(combine, contracts, folder_path = tempdir(), file_type = "parquet")
#'
#'   list.files(tempdir(),pattern = ".parquet$") # check that files were downloaded!
#' })
#' }
#' @export
nflverse_download <- function(
  ...,
  folder_path = getOption("nflreadr.download_path", default = "."),
  file_type = getOption("nflreadr.prefer", default = "rds"),
  use_hive = file_type %in% c("parquet", "csv"),
  .token = "default"
) {
  rlang::check_installed(c("piggyback (>= 0.1.2)", "fs", "gh"))

  if (.token == "default") {
    .token <- gh::gh_token()
  }

  releases <- as.character(rlang::ensyms(...))
  file_type <- rlang::arg_match0(file_type, c("rds", "csv", "parquet"))

  stopifnot(
    length(folder_path) == 1,
    is.character(folder_path),
    length(use_hive) == 1,
    is.logical(use_hive)
  )

  if (use_hive && file_type == "rds") {
    cli::cli_warn(
      "{.fn arrow::open_dataset} can't read {.val rds} files, use \\
      {.code file_type = \"parquet\"} or {.val csv} with \\
      {.code use_hive = TRUE}."
    )
  }

  all_releases <- nflverse_pb_releases(
    repo = "nflverse/nflverse-data",
    verbose = FALSE,
    .token = .token
  )

  if (!isTRUE(releases) && !all(releases %in% all_releases$tag_name)) {
    missing <- releases[!releases %in% all_releases$tag_name]
    cli::cli_warn(
      "Could not find {.val {missing}} in nflverse-data releases. Skipping."
    )
    releases <- releases[releases %in% all_releases$tag_name]
  }

  if (isTRUE(releases)) {
    releases <- all_releases$tag_name
  }

  if (length(releases) == 0) {
    cli::cli_abort("No matching releases to download.")
  }

  fs::dir_create(file.path(folder_path, releases))

  file_list <- nflverse_pb_list(
    repo = "nflverse/nflverse-data",
    tag = releases,
    .token = .token
  )

  data.table::setDT(file_list)

  file_name <- NULL
  tag <- NULL
  path <- NULL
  .season <- NULL

  download_list <- file_list[
    grepl(paste0("\\.", file_type, "$"), file_name),
    list(file_name, tag, path = file.path(folder_path, tag))
  ]

  if (use_hive) {
    download_list <- nflverse_hive_paths(download_list)
    fs::dir_create(download_list$path)
  }

  if (!all(releases %in% download_list$tag)) {
    missing <- releases[!releases %in% download_list$tag]
    cli::cli_warn(
      "Could not find files of type {.val {file_type}} for the following {cli::qty(missing)} release{?s}: {.val {missing}}. Please try another file type."
    )
  }

  cli::cli_alert_info(
    "Now downloading {.val {nrow(download_list)}} file{?s} to {.file {folder_path}}."
  )

  lapply(
    split(x = download_list, by = "path", drop = TRUE, flatten = FALSE),
    function(x) {
      piggyback::pb_download(
        file = x$file_name,
        dest = x$path[[1]],
        repo = "nflverse/nflverse-data",
        tag = x$tag[[1]],
        overwrite = TRUE,
        .token = .token
      )
      invisible(NULL)
    }
  )

  cli::cli_alert_success(
    "Downloaded {.val {nrow(download_list)}} file{?s} to {.file {folder_path}}."
  )

  return(invisible(download_list))
}

# Hive partitions for nflverse_download(use_hive = TRUE). Files named
# `<dataset>_<season>` (or `<dataset>_<season>_<suffix>`, as in nextgen_stats)
# go to `season=<season>` folders. A release with more than one dataset gets a
# folder per dataset, so that each folder can be read with
# arrow::open_dataset(). Files that combine the seasons of a dataset are
# skipped, because they would read the same rows twice.
nflverse_hive_paths <- function(download_list) {
  tag <- path <- .season <- .dataset <- NULL

  download_list <- data.table::copy(download_list)
  stem <- sub("\\.[a-z]+$", "", download_list$file_name)
  has_season <- grepl("_[0-9]{4}(_|$)", stem)
  download_list[, `:=`(
    .season = data.table::fifelse(
      has_season,
      sub("^.*_([0-9]{4})(_.*)?$", "\\1", stem),
      NA_character_
    ),
    .dataset = sub("_[0-9]{4}(_|$)", "\\1", stem)
  )]

  keep <- download_list[,
    .I[!is.na(.season) | !.dataset %in% .dataset[!is.na(.season)]],
    by = tag
  ]$V1
  download_list <- download_list[keep]

  download_list[,
    path := {
      by_dataset <- !all(is.na(.season)) && data.table::uniqueN(.dataset) > 1
      dataset_path <- if (by_dataset) file.path(path, .dataset) else path
      data.table::fifelse(
        is.na(.season),
        dataset_path,
        file.path(dataset_path, paste0("season=", .season))
      )
    },
    by = tag
  ]

  download_list[, .dataset := NULL][]
}


#' List all available nflverse releases
#'
#' @description This functions lists all nflverse data releases that are available
#'   in the nflverse-data repo. Release names can be used for downloads in
#'   [`nflverse_download()`].
#'
#' @param .token a GitHub API token, `"default"` uses `gh::gh_token()`
#'
#' @examples
#' \dontshow{
#' .for_cran()
#' # Change option for better output
#' old <- options(piggyback.verbose = FALSE)
#' }
#' \donttest{
#'
#' try( # avoids cran failures, can skip in normal usage
#' nflverse_releases()
#' )
#' }
#' \dontshow{
#' # Restore old options
#' options(old)
#' }
#'
#' @return A dataframe containing release names, release descriptions, and
#'   other relevant release information.
#' @export
nflverse_releases <- function(.token = "default") {
  rlang::check_installed(c("piggyback (>= 0.1.2)", "gh"))
  if (.token == "default") {
    # we don't set the default .token arg to gh::gh_token because
    # gh is a suggested dependency and not necessarily installed
    .token <- gh::gh_token()
  }
  releases <- nflverse_pb_releases(
    repo = "nflverse/nflverse-data",
    .token = .token
  )
  assets <- nflverse_pb_list(repo = "nflverse/nflverse-data", .token = .token)
  data.table::setDT(assets)

  # define variables to prevent NSE check NOTE
  timestamp <- NULL
  file_name <- NULL
  tag <- NULL

  release_summary <- assets[,
    list(
      timestamp = format(max(timestamp), tz = "America/Toronto", usetz = TRUE),
      rds = sum(grepl("rds$", file_name)),
      parquet = sum(grepl("parquet$", file_name)),
      csv = sum(grepl("csv$", file_name)),
      csv_gz = sum(grepl("csv.gz$", file_name)),
      zip = sum(grepl("zip$", file_name))
    ),
    by = tag
  ][order(timestamp, decreasing = TRUE)]

  out <- data.table::data.table(
    release_name = releases$tag_name,
    release_description = trimws(gsub(
      "\\s*[\r\n]+\\s*",
      " ",
      releases$release_body
    ))
  )[release_summary, on = c("release_name" = "tag")]

  out <- make_nflverse_data(out, "release listing")

  return(out)
}

# Wrappers of the piggyback functions that list releases and assets, so that
# tests can mock them with `local_mocked_bindings()`.
nflverse_pb_releases <- function(...) piggyback::pb_releases(...)
nflverse_pb_list <- function(...) piggyback::pb_list(...)
