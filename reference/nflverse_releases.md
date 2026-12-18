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
#> ℹ Data updated: 2026-12-18 16:14:11 UTC
#> # A tibble: 25 × 8
#>    release_name   release_description timestamp   rds parquet   csv csv_gz   zip
#>    <chr>          <chr>               <chr>     <int>   <int> <int>  <int> <int>
#>  1 schedules      NFL game/schedule … 2026-12-…     1       1     1      1     0
#>  2 pfr_advstats   PFR Adv Stats data… 2026-12-…    76      40    40     16     0
#>  3 snap_counts    Snap counts data, … 2026-12-…    30      30    31     30     0
#>  4 espn_data      ESPN Stats          2026-12-…     2       2     2      2     0
#>  5 stats_team     Team stats in diff… 2026-12-…   111     111   111    111     0
#>  6 stats_player   Player stats in di… 2026-12-…   111     111   111    111     0
#>  7 pbp            Play by play data,… 2026-12-…    28      28    28     28    23
#>  8 players        Player information… 2026-12-…     1       1     1      1     0
#>  9 rosters        Roster data, acces… 2026-12-…   107     107   107     29     0
#> 10 weekly_rosters Week-level rosters… 2026-12-…    25      25    25     25     0
#> # ℹ 15 more rows
# }
```
