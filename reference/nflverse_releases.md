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
#> ℹ Data updated: 2026-12-10 14:05:00 UTC
#> # A tibble: 25 × 8
#>    release_name   release_description timestamp   rds parquet   csv csv_gz   zip
#>    <chr>          <chr>               <chr>     <int>   <int> <int>  <int> <int>
#>  1 schedules      "NFL game/schedule… 2026-12-…     1       1     1      1     0
#>  2 snap_counts    "Snap counts data,… 2026-12-…    30      30    31     30     0
#>  3 players        "Player informatio… 2026-12-…     1       1     1      1     0
#>  4 pfr_advstats   "PFR Adv Stats dat… 2026-12-…    76      40    40     16     0
#>  5 stats_team     "Team stats in dif… 2026-12-…   111     111   111    111     0
#>  6 stats_player   "Player stats in d… 2026-12-…   111     111   111    111     0
#>  7 pbp            "Play by play data… 2026-12-…    28      28    28     28    23
#>  8 contracts      "OverTheCap contra… 2026-12-…     2       1     0      0     0
#>  9 players_compo… "Component files f… 2026-12-…     2       2     2      2     0
#> 10 rosters        "Roster data, acce… 2026-12-…   107     107   107      4     0
#> # ℹ 15 more rows
# }
```
