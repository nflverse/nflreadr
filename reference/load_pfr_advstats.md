# Load Advanced Stats from PFR

Loads advanced player stats provided by Pro Football Reference (PFR),
starting with the 2018 season, primarily to augment existing nflverse
data. `summary_level` chooses between two different datasets with
different columns: stats per game (the default) or stats per season. The
season data is not a sum of the weekly data. See the sections below.

## Usage

``` r
load_pfr_advstats(
  seasons = most_recent_season(),
  stat_type = c("pass", "rush", "rec", "def"),
  summary_level = c("week", "season"),
  file_type = getOption("nflreadr.prefer", default = "rds")
)
```

## Arguments

- seasons:

  a numeric vector specifying what seasons to return, if `TRUE` returns
  all available data

- stat_type:

  one of `"pass"` (default), `"rush"`, `"rec"` or `"def"`: advanced
  passing, rushing, receiving or defensive stats

- summary_level:

  one of `"week"` (default) for one row per player and game, or
  `"season"` for PFR's season stats. They come from different PFR tables
  and have different columns, see the sections below.

- file_type:

  One of `c("rds", "csv", "parquet")`. Can also be set globally with
  `options(nflreadr.prefer)`

## Value

A tibble of player statistics provided by Pro Football Reference that
supplements data in nflverse

## What each combination loads

The links show the PFR table behind each combination, with the 2025
season and its opening game as examples.

|  |  |  |
|----|----|----|
| `stat_type` | `summary_level = "week"` | `summary_level = "season"` |
| `"pass"` | [Advanced passing of a game](https://www.pro-football-reference.com/boxscores/202509040phi.htm#all_passing_advanced) | [Advanced passing of a season](https://www.pro-football-reference.com/years/2025/passing_advanced.htm) |
| `"rush"` | [Advanced rushing of a game](https://www.pro-football-reference.com/boxscores/202509040phi.htm#all_rushing_advanced) | [Advanced rushing of a season](https://www.pro-football-reference.com/years/2025/rushing_advanced.htm) |
| `"rec"` | [Advanced receiving of a game](https://www.pro-football-reference.com/boxscores/202509040phi.htm#all_receiving_advanced) | [Advanced receiving of a season](https://www.pro-football-reference.com/years/2025/receiving_advanced.htm) |
| `"def"` | [Advanced defense of a game](https://www.pro-football-reference.com/boxscores/202509040phi.htm#all_defense_advanced) | [Advanced defense of a season](https://www.pro-football-reference.com/years/2025/defense_advanced.htm) |

## Weekly data

- One row per player and game, including the playoffs (see `game_type`).

- The player ID is `pfr_player_id`.

- Passing, rushing and receiving leave out many columns of the PFR
  table. Use
  [`load_player_stats()`](https://nflreadr.nflverse.com/reference/load_player_stats.md)
  for basic stats like pass attempts, rushing yards or targets.

## Season data

- Regular season only.

- The player ID is `pfr_id`. Except for passing, most columns have PFR's
  short names, e.g. `ybc` for yards before contact (`"rush"`) or yards
  before catch (`"rec"`).

- Some stats are only available here, e.g. pocket time, run-pass
  options, play action and air yards for passing. Not every season has
  all of them.

- A player with several teams in a season has a row with the total,
  where the team (column `team` for passing, `tm` for the others) is
  `"2TM"` or `"3TM"`. From 2024 on, there is also a row for each of the
  teams, so sums over all rows count these players twice.

- Percentages in the passing data are on a scale of 0 to 100 (e.g.
  `drop_pct`). The other season data and the weekly data use 0 to 1.

## See also

<https://nflverse.github.io/dictionary/#pfr_passing> for the web data
dictionary of the season level passing data. The other combinations
don't have a dictionary yet.

[`dictionary_pfr_passing`](https://nflreadr.nflverse.com/reference/dictionary_pfr_passing.md)
for the data dictionary of the season level passing data as bundled
within the package

Issues with this data should be filed here:
<https://github.com/nflverse/nflverse-pfr>

## Examples

``` r
# \donttest{
try({ # prevents cran errors
  # passing stats per game
  load_pfr_advstats()
  # rushing stats per season
  load_pfr_advstats(stat_type = "rush", summary_level = "season")
})
#> ── nflverse advanced rushing season stats via PFR ──────────────────────────────
#> ℹ Data updated: 2026-12-23 06:01:34 UTC
#> # A tibble: 339 × 19
#>    season player    pfr_id tm      age pos       g    gs   att   yds    td   x1d
#>     <int> <chr>     <chr>  <chr> <dbl> <chr> <dbl> <dbl> <dbl> <dbl> <dbl> <dbl>
#>  1   2026 James Co… CookJ… BUF      27 RB       14    14   290  1441    NA    79
#>  2   2026 Jahmyr G… GibbJ… DET      24 RB       13    13   286  1470    NA    86
#>  3   2026 Chuba Hu… HubbC… CAR      27 RB       14    14   274  1354    NA    81
#>  4   2026 Tony Pol… PollT… TEN      29 RB       14    14   263  1123    NA    61
#>  5   2026 Bijan Ro… RobiB… ATL      24 RB       14    14   258  1219    NA    63
#>  6   2026 Jonathan… TaylJ… IND      27 RB       14    14   251  1016    NA    53
#>  7   2026 Bucky Ir… IrviB… TB       24 RB       13    13   247  1170    NA    60
#>  8   2026 Javonte … WillJ… DAL      26 RB       14    14   246   957    NA    51
#>  9   2026 Derrick … HenrD… BAL      32 RB       14    14   243   942    NA    48
#> 10   2026 Kenneth … WalkK… KC       26 RB       11    11   223  1104    NA    63
#> # ℹ 329 more rows
#> # ℹ 7 more variables: ybc <dbl>, ybc_att <dbl>, yac <dbl>, yac_att <dbl>,
#> #   brk_tkl <dbl>, att_br <dbl>, loaded <date>
# }
```
