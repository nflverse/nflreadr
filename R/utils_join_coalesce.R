#' Coalescing join
#'
#' EXPERIMENTAL! This function joins two dataframes together by key, and then coalesces any
#' columns that have shared names (i.e. fills in NAs). A utility function primarily
#' used internally within nflverse to help build player IDs
#'
#' @param x,y dataframes. Will be coerced to data.table
#' @param by keys to join on, as a plain or named character vector
#' @param type one of "left" (all rows of x and matching rows of y),
#' "inner" (matching rows of x and y), "full" (all rows of x and y)
#' @param by.x,by.y alternate form of keys to join on - if provided, will override `by`.
#' @param incomparables key values to NOT match on, i.e. NA should not match on
#' NA. Applies to every key column. Rows with such a key are kept as unmatched
#' rows. Use `NULL` to match all values, including NA.
#' @param sort whether to sort output by the join keys. If `FALSE`, rows keep
#' the order of x. Rows that are only in y come last.
#' @param ... not used
#'
#' @return a data.frame joining x and y dataframes together, with every column from
#' both x and y and patching NA values in x with those in y.
#'
#'
#' @examples
#' \dontshow{.for_cran()}
#' x <- data.frame(id1 = c(NA_character_,letters[1:4]), a = c(1,NA,3,NA,5), b = 1:5 * 10)
#' y <- data.frame(id2 = c(letters[3:11],NA_character_), a = -(1:10), c = 1:10 * 100)
#'
#' join_coalesce(x,y, by = c("id1"="id2"))
#' join_coalesce(x,y, by.x = "id1", by.y = "id2")
#' join_coalesce(x,y, by = c("id1"="id2"), type = "inner")
#' join_coalesce(x,y, by = c("id1"="id2"), type = "full")
#'
#' @export
join_coalesce <- function(
  x,
  y,
  by = NULL,
  type = c("left", "inner", "full"),
  ...,
  by.x = NULL,
  by.y = NULL,
  sort = TRUE,
  incomparables = c(NA, NaN)
) {
  # `...` isn't checked because nflverse-rosters passes `na_matches = "never"`.
  # Once it no longer does, use rlang::check_dots_empty() here.
  type <- rlang::arg_match0(type, c("left", "inner", "full"))

  stopifnot(
    is.data.frame(x),
    is.data.frame(y),
    !"..no_match" %in% c(names(x), names(y)), # used as helper column below
    length(by.x) == length(by.y),
    (is.character(by) && length(by) >= 1) ||
      (is.character(by.x) && is.character(by.y) && length(by.x) >= 1)
  )
  x <- as.data.frame(x)
  y <- as.data.frame(y)

  keys_x <- if (!is.null(by.x)) {
    by.x
  } else if (is.null(names(by))) {
    by
  } else {
    ifelse(names(by) == "", by, names(by))
  }
  keys_y <- if (!is.null(by.y)) by.y else by

  no_match_x <- has_incomparable_key(x[keys_x], incomparables)
  no_match_y <- has_incomparable_key(y[keys_y], incomparables)

  check_keys <- c(
    "Join `by` keys in x are not unique" = has_duplicates(
      x[!no_match_x, keys_x, drop = FALSE]
    ),
    "Join `by` keys in y are not unique" = has_duplicates(
      y[!no_match_y, keys_y, drop = FALSE]
    ),
    "Join `by` keys in x have NAs" = anyNA(x[keys_x]),
    "Join `by` keys in y have NAs" = anyNA(y[keys_y])
  )

  if (any(check_keys)) {
    cli::cli_warn(
      names(check_keys)[which(check_keys)]
    )
  }

  joined_cols <- c(setdiff(names(x), keys_x), setdiff(names(y), keys_y))
  dupl_cols <- joined_cols[duplicated(joined_cols)]

  # merge.data.table(incomparables = ) drops rows with incomparable keys, even in
  # left and full joins. This extra key is 0 for all other rows and unique for
  # rows with incomparable keys, so those rows can't match but are kept.
  x[["..no_match"]] <- no_match_x * seq_len(nrow(x))
  y[["..no_match"]] <- no_match_y * -seq_len(nrow(y))

  merged_df <- merge(
    x = data.table::as.data.table(x),
    y = data.table::as.data.table(y),
    by.x = c(keys_x, "..no_match"),
    by.y = c(keys_y, "..no_match"),
    all.x = type %in% c("left", "full"),
    all.y = type == "full",
    sort = FALSE,
    allow.cartesian = TRUE,
    suffixes = c("..x", "..y")
  )
  data.table::setDF(merged_df)

  for (col in dupl_cols) {
    merged_df[[col]] <- coalesce_columns(
      merged_df[[paste0(col, "..x")]],
      merged_df[[paste0(col, "..y")]]
    )
  }

  out <- merged_df[c(keys_x, unique(joined_cols))]

  # data.table sorts in the C locale and puts NA first, order() doesn't
  if (sort) {
    out <- out[do.call(order, unname(out[keys_x])), , drop = FALSE]
    rownames(out) <- NULL
  }

  return(out)
}

has_duplicates <- function(keys) {
  anyDuplicated(data.table::as.data.table(keys)) > 0
}

has_incomparable_key <- function(keys, incomparables) {
  # like in merge.data.frame(), FALSE means that all values can match
  if (isFALSE(incomparables)) {
    incomparables <- NULL
  }
  values <- incomparables[!is.na(incomparables)]
  is_incomparable <- lapply(keys, function(key) {
    (anyNA(incomparables) & is.na(key)) | key %in% values
  })
  Reduce(`|`, is_incomparable)
}

# Columns that are all NA are often logical, no matter what they should hold
coalesce_columns <- function(x, y) {
  if (is.logical(x) && all(is.na(x))) {
    return(y)
  }
  if (is.logical(y) && all(is.na(y))) {
    return(x)
  }
  x %c% y
}
