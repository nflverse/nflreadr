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

<https://nflverse.com/dictionary/#ff_rankings> for the web data
dictionary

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
#> ℹ Data updated: 2026-12-30 10:16:13 UTC
#> # A tibble: 5,830 × 25
#>    fp_page   page_type ecr_type player id    pos   team    ecr    sd  best worst
#>    <chr>     <chr>     <chr>    <chr>  <chr> <chr> <chr> <dbl> <dbl> <dbl> <dbl>
#>  1 /nfl/ran… dynasty-… dp       Kyle … 23494 DB    BAL     2.5   1.5     1     4
#>  2 /nfl/ran… dynasty-… dp       Nick … 24198 DB    WAS     3.5   0.5     3     4
#>  3 /nfl/ran… dynasty-… dp       Nick … 27053 DB    SEA     7     5       2    12
#>  4 /nfl/ran… dynasty-… dp       Budda… 16733 DB    ARI     7.5   0.5     7     8
#>  5 /nfl/ran… dynasty-… dp       Tykee… 23751 DB    TB      8     2       6    10
#>  6 /nfl/ran… dynasty-… dp       Brian… 25235 DB    DET    12    10       2    22
#>  7 /nfl/ran… dynasty-… dp       Quent… 24302 DB    LAR    12.5   3.5     9    16
#>  8 /nfl/ran… dynasty-… dp       Dillo… 27967 DB    CHI    14    13       1    27
#>  9 /nfl/ran… dynasty-… dp       Jessi… 17544 DB    JAC    14     7       7    21
#> 10 /nfl/ran… dynasty-… dp       Jerem… 19429 DB    LV     14.5   1.5    13    16
#> # ℹ 5,820 more rows
#> # ℹ 14 more variables: sportsdata_id <chr>, player_filename <chr>,
#> #   yahoo_id <chr>, cbs_id <chr>, player_owned_avg <dbl>,
#> #   player_owned_espn <dbl>, player_owned_yahoo <dbl>, player_image_url <chr>,
#> #   player_square_image_url <chr>, rank_delta <dbl>, bye <dbl>,
#> #   mergename <chr>, scrape_date <date>, tm <chr>
# }
```
