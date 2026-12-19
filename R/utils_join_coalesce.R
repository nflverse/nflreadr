#' Coalescing join
#'
#' EXPERIMENTAL! This function joins two dataframes together by key, and then coalesces any
#' columns that have shared names (i.e. fills in NAs). A utility function primarily
#' used internally within nflverse to help build player IDs. Rows with NA in any
#' join key never match.
#'
#' @param x,y dataframes, including tibbles and data.tables
#' @param by keys to join on, as a plain or named character vector
#' @param type one of "left" (all rows of x and matching rows of y),
#' "inner" (matching rows of x and y), "full" (all rows of x and y)
#' @param by.x,by.y alternate form of keys to join on - if provided, will override `by`.
#' @param sort whether to sort output by the join keys. If `FALSE`, rows keep
#' the order of x. Rows that are only in y come last.
#' @param ... these dots are for future extensions and must be empty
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
  sort = TRUE
) {
  rlang::check_dots_empty()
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

  joined_cols <- c(setdiff(names(x), keys_x), setdiff(names(y), keys_y))
  dupl_cols <- joined_cols[duplicated(joined_cols)]

  # data.table matches NA to NA, and merge(incomparables = NA) drops those rows
  # even in left and full joins. This extra key is 0 for complete keys and unique
  # for rows with NA keys, so those rows can't match but are kept.
  na_x <- !stats::complete.cases(x[keys_x])
  na_y <- !stats::complete.cases(y[keys_y])
  x[["..no_match"]] <- na_x * seq_len(nrow(x))
  y[["..no_match"]] <- na_y * (nrow(x) + seq_len(nrow(y)))
  keys_x_all <- c(keys_x, "..no_match")
  keys_y_all <- c(keys_y, "..no_match")
  x <- data.table::as.data.table(x)
  y <- data.table::as.data.table(y)

  check_keys <- c(
    "Join `by` keys in x are not unique" = anyDuplicated(x, by = keys_x_all) >
      0,
    "Join `by` keys in y are not unique" = anyDuplicated(y, by = keys_y_all) >
      0,
    "Join `by` keys in x have NAs" = any(na_x),
    "Join `by` keys in y have NAs" = any(na_y)
  )

  if (any(check_keys)) {
    cli::cli_warn(
      names(check_keys)[which(check_keys)]
    )
  }

  merged_df <- merge(
    x = x,
    y = y,
    by.x = keys_x_all,
    by.y = keys_y_all,
    all.x = type %in% c("left", "full"),
    all.y = type == "full",
    sort = sort,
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

  merged_df[c(keys_x, unique(joined_cols))]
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
