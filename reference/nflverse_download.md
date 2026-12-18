# Bulk download utilities via piggyback

This function downloads or updates data from the nflverse-data
repository releases, creating subfolders that match the release
structure.

## Usage

``` r
nflverse_download(
  ...,
  folder_path = getOption("nflreadr.download_path", default = "."),
  file_type = getOption("nflreadr.prefer", default = "rds"),
  use_hive = file_type %in% c("parquet", "csv"),
  .token = "default"
)
```

## Arguments

- ...:

  releases to download, provided in either unquoted or character format
  (i.e. pbp or "pbp" are both fine). Available release names can be
  listed with
  [`nflverse_releases()`](https://nflreadr.nflverse.com/reference/nflverse_releases.md)

- folder_path:

  a folder in which subfolders will be created for each release -
  defaults to path specified in `options(nflreadr.download_path)` or "."
  (the current working directory)

- file_type:

  one of `c("rds","parquet", "csv")` - defaults to file type specified
  in `options(nflreadr.prefer)` or "rds"

- use_hive:

  whether to create hive-style partition folders for each season, e.g.
  `"pbp/season=2021/play_by_play_2021.parquet"`, so that a dataset can
  be read with
  [`arrow::open_dataset()`](https://arrow.apache.org/docs/r/reference/open_dataset.html).
  See Details.

- .token:

  a GitHub API token, `"default"` uses
  [`gh::gh_token()`](https://gh.r-lib.org/reference/gh_token.html)

## Details

With `use_hive = TRUE`, files of one season go to a `season=<season>`
folder. Releases that hold more than one dataset, e.g. `pfr_advstats`,
get a folder per dataset, e.g.
`"pfr_advstats/advstats_week_def/season=2021/advstats_week_def_2021.parquet"`.
Each dataset folder can then be read with
`arrow::open_dataset("pfr_advstats/advstats_week_def")`, and a release
with one dataset with `arrow::open_dataset("pbp")`.

Files that combine all seasons of a dataset are skipped, because
[`arrow::open_dataset()`](https://arrow.apache.org/docs/r/reference/open_dataset.html)
would read their rows twice. Use `use_hive = FALSE` to download them.
Files of datasets without season files are downloaded to the release
folder or, in a release with more than one dataset, to their dataset
folder. Releases without season files are not partitioned.

Downloads don't remove files that are already in `folder_path`. Use a
new or empty `folder_path` if it holds files of another layout, e.g.
from an older version of nflreadr, or
[`arrow::open_dataset()`](https://arrow.apache.org/docs/r/reference/open_dataset.html)
reads them too.

[`arrow::open_dataset()`](https://arrow.apache.org/docs/r/reference/open_dataset.html)
can't read rds files, so use `use_hive = TRUE` with
`file_type = "parquet"` or `"csv"`.

## Examples

``` r
# \donttest{
try({
  ## could also set options like
  # options(nflreadr.download_path = tempdir(), nflreadr.prefer = "parquet")

  nflverse_download(combine, contracts, folder_path = tempdir(), file_type = "parquet")

  list.files(tempdir(),pattern = ".parquet$") # check that files were downloaded!
})
#> ⠙ 25 items, page 1 | 2ms
#> ℹ Now downloading 2 files to /tmp/RtmpmE0iQ0.
#> ✔ Downloaded 2 files to /tmp/RtmpmE0iQ0.
#> character(0)
# }
```
