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
#> ℹ Data updated: 2026-12-16 06:03:54 UTC
#> # A tibble: 25 × 8
#>    release_name   release_description timestamp   rds parquet   csv csv_gz   zip
#>    <chr>          <chr>               <chr>     <int>   <int> <int>  <int> <int>
#>  1 pfr_advstats   PFR Adv Stats data… 2026-12-…    76      40    39     16     0
#>  2 ftn_charting   Charting data prov… 2026-12-…     5       5     5      0     0
#>  3 schedules      NFL game/schedule … 2026-12-…     1       1     1      1     0
#>  4 draft_picks    Draft picks dating… 2026-12-…     1       1     1      1     0
#>  5 rosters        Roster data, acces… 2026-12-…   107     107   107     29     0
#>  6 weekly_rosters Week-level rosters… 2026-12-…    25      25    25     25     0
#>  7 officials      Officials assigned… 2026-12-…     1       1     1      1     0
#>  8 depth_charts   Depth chart data, … 2026-12-…    26      26    26      3     0
#>  9 injuries       Injuries data, acc… 2026-12-…    18      18    18      4     0
#> 10 espn_data      ESPN Stats          2026-12-…     2       2     2      2     0
#> # ℹ 15 more rows
# }
```
