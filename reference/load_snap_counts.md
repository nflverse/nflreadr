# Load Snap Counts from PFR

Loads game level snap counts stats provided by Pro Football Reference
starting with the 2012 season.

## Usage

``` r
load_snap_counts(
  seasons = most_recent_season(),
  file_type = getOption("nflreadr.prefer", default = "rds")
)
```

## Arguments

- seasons:

  a numeric vector specifying what seasons to return, if `TRUE` returns
  all available data

- file_type:

  One of `c("rds", "csv", "parquet")`. Can also be set globally with
  `options(nflreadr.prefer)`

## Value

A tibble of game-level snap counts provided by Pro Football Reference.

## See also

<https://nflreadr.nflverse.com/articles/dictionary_snap_counts.html> for
the web data dictionary

[`dictionary_snap_counts`](https://nflreadr.nflverse.com/reference/dictionary_snap_counts.md)
for the data dictionary as bundled within the package

Issues with this data should be filed here:
<https://github.com/nflverse/nflverse-pfr>

## Examples

``` r
# \donttest{
  try({ # prevents CRAN errors
  load_snap_counts()
  })
#> ── nflverse snap counts ────────────────────────────────────────────────────────
#> ℹ Data updated: 2026-11-27 12:01:32 UTC
#> # A tibble: 15,589 × 16
#>    game_id      pfr_game_id season game_type  week player pfr_player_id position
#>    <chr>        <chr>        <int> <chr>     <int> <chr>  <chr>         <chr>   
#>  1 2026_01_ARI… 202609130s…   2026 REG           1 Cole … StraCo01      G       
#>  2 2026_01_ARI… 202609130s…   2026 REG           1 Joe A… AltxJo01      T       
#>  3 2026_01_ARI… 202609130s…   2026 REG           1 Rasha… SlatRa00      T       
#>  4 2026_01_ARI… 202609130s…   2026 REG           1 Jake … SlauJa02      OL      
#>  5 2026_01_ARI… 202609130s…   2026 REG           1 Justi… HerbJu00      QB      
#>  6 2026_01_ARI… 202609130s…   2026 REG           1 Quent… JohnQu02      WR      
#>  7 2026_01_ARI… 202609130s…   2026 REG           1 Tre H… HarrTr03      WR      
#>  8 2026_01_ARI… 202609130s…   2026 REG           1 Kayod… AwosKa00      G       
#>  9 2026_01_ARI… 202609130s…   2026 REG           1 Omari… HampOm00      RB      
#> 10 2026_01_ARI… 202609130s…   2026 REG           1 Charl… KolaCh00      TE      
#> # ℹ 15,579 more rows
#> # ℹ 8 more variables: team <chr>, opponent <chr>, offense_snaps <dbl>,
#> #   offense_pct <dbl>, defense_snaps <dbl>, defense_pct <dbl>, st_snaps <dbl>,
#> #   st_pct <dbl>
# }
```
