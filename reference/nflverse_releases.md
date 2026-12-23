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
#> ℹ Data updated: 2026-12-23 09:07:40 UTC
#> # A tibble: 25 × 8
#>    release_name   release_description timestamp   rds parquet   csv csv_gz   zip
#>    <chr>          <chr>               <chr>     <int>   <int> <int>  <int> <int>
#>  1 schedules      NFL game/schedule … 2026-12-…     1       1     1      1     0
#>  2 players        Player information… 2026-12-…     1       1     1      1     0
#>  3 rosters        Roster data, acces… 2026-12-…   107     107   107     29     0
#>  4 weekly_rosters Week-level rosters… 2026-12-…    25      25    25     25     0
#>  5 contracts      OverTheCap contrac… 2026-12-…     2       1     0      0     0
#>  6 officials      Officials assigned… 2026-12-…     1       1     1      1     0
#>  7 nextgen_stats  NFL Next Gen Stats… 2026-12-…     3       3     3      3     0
#>  8 injuries       Injuries data, acc… 2026-12-…    18      18    18      4     0
#>  9 depth_charts   Depth chart data, … 2026-12-…    26      26    26      3     0
#> 10 players_compo… Component files fo… 2026-12-…     2       2     2      2     0
#> # ℹ 15 more rows
# }
```
