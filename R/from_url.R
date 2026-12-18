#' Load any rds/csv/csv.gz/parquet file from a remote URL
#'
#' @param url a vector of URLs to load into memory. If more than one URL provided, will row-bind them.
#' @param seasons a numeric vector of years that will be used to filter the dataframe's `season` column. If `TRUE` (default), does not filter.
#' @param nflverse TRUE to add nflverse_data classing and attributes.
#' @param ... named arguments that will be added as attributes to the data, e.g. `nflverse_type` = "pbp"
#'
#' @export
#'
#' @return a `data.table`, of class `nflverse_data` if `nflverse = TRUE`
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({ # prevents cran errors
#'   urls <- c("https://github.com/nflverse/nflverse-data/releases/download/rosters/roster_2020.csv",
#'             "https://github.com/nflverse/nflverse-data/releases/download/rosters/roster_2021.csv")
#'  load_from_url(urls, nflverse = TRUE, nflverse_type = "rosters for 2020 & 2021")
#' })
#' }
load_from_url <- function(url, ..., seasons = TRUE, nflverse = FALSE) {
  url <- as.character(url)

  if (length(url) == 1) {
    out <- loader(url)
    if (!isTRUE(seasons)) {
      stopifnot(is.numeric(seasons))
    }
    if (!isTRUE(seasons) && "season" %in% names(out)) {
      out <- out[out$season %in% seasons]
    }
  }

  if (length(url) > 1) {
    p <- NULL
    if (is_installed("progressr")) {
      p <- progressr::progressor(along = url)
    }
    out <- lapply(url, progressively(loader, p))
    out <- rbindlist_with_attrs(out)
  }

  if (nflverse) {
    out <- make_nflverse_data(out, ...)
  }
  return(out)
}


#' Load .rds file from a remote connection
#'
#' @param url a character url
#'
#' @section Retries and failures:
#' A download that fails with a network error or one of the HTTP status codes
#' 404, 408, 429, 500, 502, 503 or 504 is tried again, up to three tries in
#' total, after an exponential backoff (or the time the server asks for in a
#' `Retry-After` header). GitHub sometimes answers 404 for a release asset for
#' a moment, e.g. while it is replaced. Change the number of tries with
#' `options(nflreadr.retry_max_tries)`, `1` turns retries off.
#'
#' If the download still fails, or the file can't be read, the functions warn
#' and return an empty `data.table` (`raw_from_url()` returns the response or
#' the error). Set `options(nflreadr.download_failure = "error")` to throw an
#' error of class `nflreadr_download_error` (failed download) or
#' `nflreadr_read_error` (unreadable file) instead, e.g. in scheduled jobs.
#' `csv_from_url()` always throws the error. Failures are not cached.
#'
#' @export
#'
#' @return a `data.table` as created by [`readRDS()`] and
#'   [`data.table::setDT()`]
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({ # prevents cran errors
#'   rds_from_url("https://github.com/nflverse/nflverse-data/releases/download/test/combines.rds")
#' })
#' }
rds_from_url <- function(url) {
  handle_url_failure(fetch_rds(url), default = data.table::data.table())
}

fetch_rds <- function(url) {
  cache_message()
  path <- download_to_tempfile(url)
  on.exit(unlink(path))
  load <- try(readRDS(path), silent = TRUE)
  if (inherits(load, "try-error")) {
    abort_read(
      "Failed to readRDS from {.url {url}}",
      url = url,
      parent = attr(load, "condition")
    )
  }
  data.table::setDT(load)
  load
}

#' Load .csv / .csv.gz file from a remote connection
#'
#' This is a thin wrapper on data.table::fread, but memoised & cached for twenty four hours.
#'
#' @param ... passed to data.table::fread
#' @inheritDotParams data.table::fread
#' @inheritSection rds_from_url Retries and failures
#'
#' @export
#'
#' @return a `data.table` as created by [`data.table::fread()`] (a data.frame
#'   with `data.table = FALSE`)
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({ # prevents cran errors
#'   csv_from_url("https://github.com/nflverse/nflverse-data/releases/download/test/combines.csv")
#' })
#' }
csv_from_url <- function(...) {
  fetch_csv(...)
}

fetch_csv <- function(...) {
  cache_message()
  args <- list(...)
  # fread() takes the url as `input`, `file` or the first unnamed argument
  arg_names <- names(args) %||% rep("", length(args))
  i <- c(
    which(arg_names %in% c("input", "file")),
    which(arg_names == "")
  )[1]
  if (is.na(i) || !is_remote_url(args[[i]])) {
    return(data.table::fread(...))
  }
  url <- args[[i]]
  path <- download_to_tempfile(url)
  on.exit(unlink(path))
  args[[i]] <- NULL
  args$file <- path
  do.call(data.table::fread, args)
}

#' Load raw filedata from a remote connection
#'
#' This function allows you to retrieve data from a URL into raw format, which
#' can then be passed into the appropriate file-reading function. Data is memoised/cached for 24 hours.
#'
#' @param url a character url
#' @inheritSection rds_from_url Retries and failures
#'
#' @export
#'
#' @return a raw vector. If the download fails, the response (HTTP error) or
#'   the error (network error), see the section "Retries and failures".
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({ # prevents CRAN errors
#' head(raw_from_url(
#'   "https://github.com/nflverse/nflverse-data/releases/download/test/combines.rds"
#'   ),
#' 50)
#' })
#' }
raw_from_url <- function(url) {
  handle_url_failure(
    fetch_raw(url),
    # the response of an HTTP error, or the error like try() returns it
    default = function(cnd) {
      invisible(
        cnd$response %||%
          structure(
            conditionMessage(cnd),
            class = "try-error",
            condition = cnd
          )
      )
    }
  )
}

fetch_raw <- function(url) {
  cache_message()
  fetch_url(url)$content
}

#' Load .parquet file from a remote connection
#'
#' Retrieves a parquet file from URL. This function is cached
#'
#' @param url a character url
#' @inheritSection rds_from_url Retries and failures
#'
#' @export
#'
#' @return a `data.table` as parsed by [`arrow::read_parquet()`] and
#'   [`data.table::setDT()`]
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({
#'   parquet_from_url(
#'     "https://github.com/nflverse/nflverse-data/releases/download/player_stats/player_stats.parquet"
#'   )
#' })
#' }
parquet_from_url <- function(url) {
  rlang::check_installed("arrow")
  handle_url_failure(fetch_parquet(url), default = data.table::data.table())
}

fetch_parquet <- function(url) {
  cache_message()
  path <- download_to_tempfile(url)
  on.exit(unlink(path))
  content <- try(arrow::read_parquet(path), silent = TRUE)
  if (inherits(content, "try-error")) {
    abort_read(
      "Failed to parse file with {.fn arrow::read_parquet} from {.url {url}}",
      url = url,
      parent = attr(content, "condition")
    )
  }
  data.table::setDT(content)
  content
}

#' Load .qs file from a remote connection
#'
#' @description
#' `r lifecycle::badge("deprecated")`
#'
#' The underlying package qs has been removed from CRAN on 2026-01-17 so
#' nflreadr stopped the qs support
#'
#' @param url a character url
#'
#' @export
#' @keywords internal
#' @return Nothing, it always throws an error.
#'
#' @examples
#' \dontshow{.for_cran()}
#' \donttest{
#' try({
#'   qs_from_url(
#'     "https://github.com/nflverse/nflverse-data/releases/download/player_stats/player_stats.qs"
#'   )
#' })
#' }
qs_from_url <- function(url) {
  lifecycle::deprecate_stop(
    "1.6.0",
    "qs_from_url()",
    details = "Please use one of the other `*_from_url()` functions."
  )
}

cache_message <- function() {
  do_it <- getOption("nflreadr.verbose", default = interactive()) &&
    getOption("nflreadr.cache_warning", default = interactive())
  if (isTRUE(do_it)) {
    rlang::inform(
      message = c(
        "Note: nflreadr caches (i.e., stores a saved version) data by default.\nIf you expect different output try one of the following:",
        i = "Restart your R Session or",
        i = "Run `nflreadr::.clear_cache()`.",
        "To disable this warning, run `options(nflreadr.verbose = FALSE)` or add it to your .Rprofile"
      ),
      .frequency = "regularly",
      .frequency_id = "cache_message"
    )
  }
}


# Downloads -----------------------------------------------------------------

# Download `url` into memory (`path = NULL`) or to the file `path` and return
# the curl response. Transient failures are tried again with the backoff of
# httr2::req_retry(). Throws `nflreadr_download_error` if all tries fail.
fetch_url <- function(url, path = NULL) {
  max_tries <- getOption("nflreadr.retry_max_tries", default = 3)
  tries <- 0
  repeat {
    tries <- tries + 1
    resp <- tryCatch(curl_fetch(url, path), error = identity)
    if (!inherits(resp, "error") && resp$status_code < 300) {
      return(resp)
    }
    if (tries >= max_tries || !retry_is_transient(resp)) {
      break
    }
    delay <- retry_delay(resp, tries)
    cli::cli_inform(
      c(
        "!" = "{download_failure_reason(resp)} while downloading {.url {url}}.",
        "i" = "Trying again in {delay} second{?s} ({tries + 1}/{max_tries})."
      ),
      class = "nflreadr_retry"
    )
    nflreadr_sleep(delay)
  }

  cli::cli_abort(
    c(
      "{download_failure_reason(resp)} while downloading {.url {url}}.",
      "i" = "Tried {tries} time{?s}."
    ),
    class = c("nflreadr_download_error", "nflreadr_url_error"),
    url = url,
    response = if (!inherits(resp, "error")) resp,
    parent = if (inherits(resp, "error")) resp,
    call = NULL
  )
}

download_to_tempfile <- function(url) {
  # keep the extension, fread() decompresses .gz files by their name
  path <- tempfile(fileext = url_fileext(url))
  # curl writes the body of a failed response to `path` too
  withCallingHandlers(
    fetch_url(url, path),
    error = function(cnd) unlink(path)
  )
  path
}

url_fileext <- function(url) {
  file <- basename(sub("[?#].*$", "", url))
  ext <- regmatches(file, regexpr("(\\.[[:alnum:]]+)+$", file))
  if (length(ext) == 0) "" else ext
}

is_remote_url <- function(x) {
  is.character(x) && length(x) == 1 && grepl("^[a-zA-Z]+://", x)
}

# A new handle for every try, so a retry starts again at `url` instead of the
# URL it redirected to. GitHub redirects release assets to expiring URLs.
curl_fetch <- function(url, path = NULL) {
  if (is.null(path)) {
    curl::curl_fetch_memory(url, handle = curl::new_handle())
  } else {
    curl::curl_fetch_disk(url, path, handle = curl::new_handle())
  }
}

nflreadr_sleep <- function(seconds) {
  Sys.sleep(seconds)
}

retry_is_transient <- function(resp) {
  # network errors like timeouts or reset connections
  if (inherits(resp, "error")) {
    return(TRUE)
  }
  # GitHub sometimes answers 404 for a release asset for a moment, e.g.
  # while it is replaced
  resp$status_code %in% c(404, 408, 429, 500, 502, 503, 504)
}

# The Retry-After header if the server sends seconds, otherwise truncated
# exponential backoff with full jitter like httr2:::backoff_default()
retry_delay <- function(resp, tries) {
  after <- NA_real_
  if (!inherits(resp, "error")) {
    header <- curl::parse_headers_list(resp$headers)[["retry-after"]]
    if (!is.null(header)) {
      after <- suppressWarnings(as.numeric(header))
    }
  }
  if (is.na(after)) {
    round(min(stats::runif(1, min = 1, max = 2^tries), 60), 1)
  } else {
    min(max(after, 0), 60)
  }
}

download_failure_reason <- function(resp) {
  if (inherits(resp, "error")) {
    "Network error"
  } else {
    paste("HTTP error", resp$status_code)
  }
}

abort_read <- function(message, url, parent, env = rlang::caller_env()) {
  cli::cli_abort(
    message,
    class = c("nflreadr_read_error", "nflreadr_url_error"),
    url = url,
    parent = parent,
    call = NULL,
    .envir = env
  )
}

# Turn a failed download or read into a warning and `default` (a value, or a
# function of the condition), unless options(nflreadr.download_failure =
# "error"). The memoised fetch_*() functions throw the errors, so failures are
# never cached.
handle_url_failure <- function(expr, default) {
  failure <- getOption("nflreadr.download_failure", default = "warn")
  failure <- rlang::arg_match0(
    failure,
    c("warn", "error"),
    arg_nm = "nflreadr.download_failure"
  )
  if (failure == "error") {
    return(expr)
  }
  tryCatch(expr, nflreadr_url_error = function(cnd) {
    cli::cli_warn(
      c(
        rlang::cnd_header(cnd),
        rlang::cnd_body(cnd),
        "i" = "Set {.code options(nflreadr.download_failure = \"error\")} to throw an error instead."
      ),
      class = "nflreadr_download_warning",
      parent = cnd$parent
    )
    if (is.function(default)) default(cnd) else default
  })
}

loader <- function(url) {
  switch(
    detect_filetype(url),
    "rds" = rds_from_url(url),
    "parquet" = parquet_from_url(url),
    "csv" = csv_from_url(url)
  )
}

detect_filetype <- function(url) {
  tools::file_ext(gsub(x = url, pattern = ".gz$", replacement = ""))
}
