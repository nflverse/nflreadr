# data dictionary checking
devtools::load_all()
library(dplyr)
library(skimr)
library(waldo)
library(data.table)

dict_check <- function(df, dict) {
  actual_vars <- df |>
    skimr::skim() |>
    dplyr::pull(skim_variable) |>
    sort()
  dictionary_vars <- dict |>
    dplyr::pull(1) |>
    # drop rows documenting fields nested inside a list/data.frame column,
    # e.g. "season_history$year", which have no top-level equivalent to compare
    (\(x) x[!grepl("\\$", x)])() |>
    sort()

  waldo::compare(actual_vars, dictionary_vars, max_diffs = Inf)
}

load_pbp() |>
  dict_check(dictionary_pbp)

load_rosters() |>
  dict_check(dictionary_rosters)

load_player_stats(stat_type = "offense") |>
  dict_check(dictionary_player_stats)

load_schedules() |>
  dict_check(dictionary_schedules)

load_snap_counts() |>
  dict_check(dictionary_snap_counts)

load_ff_playerids() |>
  dict_check(dictionary_ff_playerids)

load_ff_rankings() |>
  dict_check(dictionary_ff_rankings)

lapply(c("weekly", "pbp_pass", "pbp_rush"), \(.x) {
  load_ff_opportunity(stat_type = .x)
}) |>
  data.table::rbindlist(use.names = TRUE, fill = T) |>
  dict_check(dictionary_ff_opportunity)

lapply(c("passing", "rushing", "receiving"), \(.x) {
  load_nextgen_stats(stat_type = .x)
}) |>
  data.table::rbindlist(use.names = TRUE, fill = T) |>
  dict_check(dictionary_nextgen_stats)

# the week level has all columns of the season level
load_espn_qbr(summary_type = "week") |>
  dict_check(dictionary_espn_qbr)

load_combine() |>
  dict_check(dictionary_combine)

load_draft_picks() |>
  dict_check(dictionary_draft_picks)

load_injuries(2024) |>
  dict_check(dictionary_injuries)

load_depth_charts() |>
  dict_check(dictionary_depth_charts)

load_trades() |>
  dict_check(dictionary_trades)

load_transactions() |>
  dict_check(dictionary_transactions)

load_officials() |>
  dict_check(dictionary_officials)

load_contracts() |>
  dict_check(dictionary_contracts)

load_ftn_charting() |>
  dict_check(dictionary_ftn_charting)
