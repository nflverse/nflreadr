# List all available nflverse releases

This functions lists all nflverse data releases that are available in
the nflverse-data repo. Release names can be used for downloads in
[`nflverse_download()`](https://nflreadr.nflverse.com/reference/nflverse_download.md).

## Usage

``` r
nflverse_releases(.token = "default")
```

## Arguments

- .token:

  a GitHub API token, `"default"` uses
  [`gh::gh_token()`](https://gh.r-lib.org/reference/gh_token.html)

## Value

A dataframe containing release names, release descriptions, and other
relevant release information.

## Examples

``` r
# \donttest{

try( # avoids cran failures, can skip in normal usage
nflverse_releases()
)
#> ── nflverse release listing ────────────────────────────────────────────────────
#> ℹ Data updated: 2026-11-28 11:34:51 UTC
#> # A tibble: 25 × 8
#>    release_name   release_description timestamp   rds parquet   csv csv_gz   zip
#>    <chr>          <chr>               <chr>     <int>   <int> <int>  <int> <int>
#>  1 schedules      "NFL game/schedule… 2026-11-…     1       1     1      1     0
#>  2 espn_data      "ESPN Stats"        2026-11-…     2       2     2      2     0
#>  3 contracts      "OverTheCap contra… 2026-11-…     2       1     0      0     0
#>  4 players_compo… "Component files f… 2026-11-…     2       2     2      2     0
#>  5 pfr_advstats   "PFR Adv Stats dat… 2026-11-…    76      40    40     16     0
#>  6 stats_team     "Team stats in dif… 2026-11-…   111     111   111    111     0
#>  7 stats_player   "Player stats in d… 2026-11-…   111     111   111    111     0
#>  8 pbp            "Play by play data… 2026-11-…    28      28    28     28    23
#>  9 rosters        "Roster data, acce… 2026-11-…   107     107   107      4     0
#> 10 weekly_rosters "Week-level roster… 2026-11-…    25      25    25      3     0
#> # ℹ 15 more rows
# }
```
