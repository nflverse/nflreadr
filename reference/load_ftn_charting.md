# Load FTN Charting Data

FTN Data manually charts plays and has graciously provided a subset of
their charting data to be published via the nflverse. Data is available
from the 2022 season onwards and is charted within 48 hours following
each game. This data is released under the [CC-BY-SA
4.0](https://creativecommons.org/licenses/by-sa/4.0/) Creative Commons
license and attribution must be made to **FTN Data via nflverse**

## Usage

``` r
load_ftn_charting(
  seasons = most_recent_season(),
  file_type = getOption("nflreadr.prefer", default = "rds")
)
```

## Source

FTNData.com

## Arguments

- seasons:

  a numeric vector of seasons to return, defaults to most recent season.
  If set to `TRUE`, returns all available data. Data available from 2022
  onwards.

- file_type:

  One of `c("rds", "csv", "parquet")`. Can also be set globally with
  `options(nflreadr.prefer)`

## Value

Play-level manual charting data from FTN Data

## See also

<https://ftnfantasy.com/stats/sports-data>

`vignette("Data Dictionary - FTN Charting")`

<https://nflreadr.nflverse.com/articles/dictionary_ftn_charting.html>
for the web data dictionary

Other ftn_charting:
[`dictionary_ftn_charting`](https://nflreadr.nflverse.com/reference/dictionary_ftn_charting.md)

## Author

FTN Data

## Examples

``` r
# \donttest{
  try({ # prevents cran errors
  load_ftn_charting()
  })
#> ── nflverse FTN Charting Data - please attribute to 'ftndata.com via nflverse' ─
#> ℹ Data updated: 2026-11-26 00:02:03 UTC
#> # A tibble: 27,636 × 29
#>    ftn_game_id nflverse_game_id season  week ftn_play_id nflverse_play_id
#>  *       <int> <chr>             <int> <int>       <int>            <int>
#>  1        7035 2026_02_DET_BUF    2026     2     1156017               40
#>  2        7035 2026_02_DET_BUF    2026     2     1156018               74
#>  3        7035 2026_02_DET_BUF    2026     2     1156019               99
#>  4        7035 2026_02_DET_BUF    2026     2     1156020              121
#>  5        7035 2026_02_DET_BUF    2026     2     1156021              156
#>  6        7035 2026_02_DET_BUF    2026     2     1156022              194
#>  7        7035 2026_02_DET_BUF    2026     2     1156023              216
#>  8        7035 2026_02_DET_BUF    2026     2     1156024              243
#>  9        7035 2026_02_DET_BUF    2026     2     1156025              273
#> 10        7035 2026_02_DET_BUF    2026     2     1156026              295
#> # ℹ 27,626 more rows
#> # ℹ 23 more variables: starting_hash <chr>, qb_location <chr>,
#> #   n_offense_backfield <int>, n_defense_box <int>, is_no_huddle <lgl>,
#> #   is_motion <lgl>, is_play_action <lgl>, is_screen_pass <lgl>, is_rpo <lgl>,
#> #   is_trick_play <lgl>, is_qb_out_of_pocket <lgl>,
#> #   is_interception_worthy <lgl>, is_throw_away <lgl>, read_thrown <chr>,
#> #   is_catchable_ball <lgl>, is_contested_ball <lgl>, …
# }
```
