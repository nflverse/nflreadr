# Load Latest FantasyPros Rankings

Accesses DynastyProcess.com's repository of the latest FP expert
consensus rankings - updated on a weekly basis.

## Usage

``` r
load_ff_rankings(type = c("draft", "week", "all"))
```

## Arguments

- type:

  one of "draft" (preseason), "week" (this week, inseason), or "all"
  (full archive)

## Value

a dataframe of expert consensus rankings

## See also

<https://nflreadr.nflverse.com/articles/dictionary_ff_rankings.html> for
the web data dictionary

<https://www.fantasypros.com> for the source of data

Issues with this data should be filed here:
<https://github.com/dynastyprocess/data>

## Examples

``` r
# \donttest{
try({ # prevents cran errors
load_ff_rankings()
})
#> ── nflverse FP expert rankings ─────────────────────────────────────────────────
#> ℹ Data updated: 2026-11-28 11:34:11 UTC
#> # A tibble: 6,175 × 25
#>    fp_page   page_type ecr_type player id    pos   team    ecr    sd  best worst
#>    <chr>     <chr>     <chr>    <chr>  <chr> <chr> <chr> <dbl> <dbl> <dbl> <dbl>
#>  1 /nfl/ran… dynasty-… dp       Kyle … 23494 DB    BAL    1.67  1.49     1     5
#>  2 /nfl/ran… dynasty-… dp       Nick … 27053 DB    SEA    2.17  0.69     1     3
#>  3 /nfl/ran… dynasty-… dp       Derwi… 17310 DB    LAC    4.83  1.34     3     7
#>  4 /nfl/ran… dynasty-… dp       Budda… 16733 DB    ARI    6.5   1.61     5     9
#>  5 /nfl/ran… dynasty-… dp       Tykee… 23751 DB    TB     8.5   4.46     3    17
#>  6 /nfl/ran… dynasty-… dp       Nick … 24198 DB    WAS    9.5   6.97     2    21
#>  7 /nfl/ran… dynasty-… dp       Jessi… 17544 DB    JAC   12.3   5.19     7    23
#>  8 /nfl/ran… dynasty-… dp       Kam C… 19459 DB    LAR   12.7   9.25     3    25
#>  9 /nfl/ran… dynasty-… dp       Talan… 22817 DB    DEN   13.2   2.85    10    19
#> 10 /nfl/ran… dynasty-… dp       Antoi… 19266 DB    TB    13.8  11.0      6    37
#> # ℹ 6,165 more rows
#> # ℹ 14 more variables: sportsdata_id <chr>, player_filename <chr>,
#> #   yahoo_id <chr>, cbs_id <chr>, player_owned_avg <dbl>,
#> #   player_owned_espn <dbl>, player_owned_yahoo <dbl>, player_image_url <chr>,
#> #   player_square_image_url <chr>, rank_delta <dbl>, bye <dbl>,
#> #   mergename <chr>, scrape_date <date>, tm <chr>
# }
```
