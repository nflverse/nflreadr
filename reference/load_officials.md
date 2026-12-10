# Load Officials

Loads data on which officials are assigned to oversee a specific game.
Data available from 2001 onwards, extracted from the NFL's official game
reports.

## Usage

``` r
load_officials(
  seasons = TRUE,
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

A tibble with one row per game per official.

## See also

<https://nflreadr.nflverse.com/articles/dictionary_officials.html> for a
web version of the dictionary

[`dictionary_officials`](https://nflreadr.nflverse.com/reference/dictionary_officials.md)
for the data dictionary as bundled within the package

Issues with this data should be filed here:
<https://github.com/nflverse/nflreadr> and it will be triaged
appropriately.

## Examples

``` r
# \donttest{
try({ # prevents cran errors
  load_officials()
})
#> ── nflverse officials ──────────────────────────────────────────────────────────
#> ℹ Data updated: 2026-12-10 07:01:25 UTC
#> # A tibble: 55,047 × 8
#>    game_id   official_name position jersey_number official_id season season_type
#>    <chr>     <chr>         <chr>            <int> <chr>        <int> <chr>      
#>  1 2001_01_… Bill Etzler   Referee             NA OFF0001       2001 REG        
#>  2 2001_01_… Wes Fritz     Umpire              NA OFF0002       2001 REG        
#>  3 2001_01_… Lynn Lawhon   Head Li…            NA OFF0003       2001 REG        
#>  4 2001_01_… Larry Morrow  Line Ju…            NA OFF0004       2001 REG        
#>  5 2001_01_… Milt Hagans   Side Ju…            NA OFF0005       2001 REG        
#>  6 2001_01_… Steve Fredri… Field J…            NA OFF0006       2001 REG        
#>  7 2001_01_… William Heid… Back Ju…            NA OFF0007       2001 REG        
#>  8 2001_01_… Dick Creed    Replay …            NA OFF0008       2001 REG        
#>  9 2001_01_… Al Hynes      Referee             45 OFF0009       2001 REG        
#> 10 2001_01_… Mike Semches… Umpire             122 OFF0010       2001 REG        
#> # ℹ 55,037 more rows
#> # ℹ 1 more variable: week <int>
# }
```
