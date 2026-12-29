# Load Transactions

Loads player transactions: signings, trades, waivers, reserve list
moves, terminations and others. Data available from 1990 onwards.

The source lacks some transactions: reserve/future deals, activations
from a reserve list, releases from the practice squad and the
non-football injury and illness lists. So the data can't be used to
rebuild a team's roster on a given day. For draft picks in trades, see
[`load_trades()`](https://nflreadr.nflverse.com/reference/load_trades.md).

## Usage

``` r
load_transactions(
  seasons = most_recent_season(roster = TRUE),
  file_type = getOption("nflreadr.prefer", default = "rds")
)
```

## Arguments

- seasons:

  a numeric vector of seasons to return, data available since 1990.
  Defaults to latest season available. If `TRUE`, returns all available
  data. A season is the league year, which starts in March, so
  transactions in January and February usually belong to the previous
  season. A new season is available from March 15, even if the league
  year starts a few days earlier.

- file_type:

  One of `c("rds", "csv", "parquet")`. Can also be set globally with
  `options(nflreadr.prefer)`

## Value

A tibble with one row per transaction.

## See also

<https://nflverse.com/dictionary/#transactions> for a web version of the
dictionary

[`dictionary_transactions`](https://nflreadr.nflverse.com/reference/dictionary_transactions.md)
for the data dictionary as bundled within the package

Issues with this data should be filed here:
<https://github.com/nflverse/nflverse-data>

## Examples

``` r
# \donttest{
try({ # prevents cran errors
  load_transactions(2025)
})
#> ── nflverse transactions ───────────────────────────────────────────────────────
#> ℹ Data updated: 2026-12-25 23:18:36 UTC
#> # A tibble: 6,923 × 12
#>    season date       transaction_type transaction_code description       gsis_id
#>     <int> <date>     <chr>            <chr>            <chr>             <chr>  
#>  1   2025 2025-03-12 trades           TR01             Traded            00-003…
#>  2   2025 2025-03-12 trades           TR01             Traded            00-003…
#>  3   2025 2025-03-12 trades           TR01             Traded            00-003…
#>  4   2025 2025-03-12 trades           TR01             Traded            00-003…
#>  5   2025 2025-03-12 trades           TR01             Traded            00-003…
#>  6   2025 2025-03-12 signings         FA02             Unrestricted Fre… 00-003…
#>  7   2025 2025-03-12 trades           TR01             Traded            00-003…
#>  8   2025 2025-03-12 trades           TR01             Traded            00-003…
#>  9   2025 2025-03-12 trades           TR01             Traded            00-003…
#> 10   2025 2025-03-12 trades           TR01             Traded            00-003…
#> # ℹ 6,913 more rows
#> # ℹ 6 more variables: esb_id <chr>, full_name <chr>, first_name <chr>,
#> #   last_name <chr>, from_team <chr>, to_team <chr>
# }
```
