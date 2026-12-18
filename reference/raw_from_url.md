# Load raw filedata from a remote connection

This function allows you to retrieve data from a URL into raw format,
which can then be passed into the appropriate file-reading function.
Data is memoised/cached for 24 hours.

## Usage

``` r
raw_from_url(url)
```

## Arguments

- url:

  a character url

## Value

a raw vector. If the download fails, the response (HTTP error) or the
error (network error), see the section "Retries and failures".

## Retries and failures

A download that fails with a network error or one of the HTTP status
codes 404, 408, 429, 500, 502, 503 or 504 is tried again, up to three
tries in total, after an exponential backoff (or the time the server
asks for in a `Retry-After` header). GitHub sometimes answers 404 for a
release asset for a moment, e.g. while it is replaced. Change the number
of tries with `options(nflreadr.retry_max_tries)`, `1` turns retries
off.

If the download still fails, or the file can't be read, the functions
warn and return an empty `data.table` (`raw_from_url()` returns the
response or the error). Set
`options(nflreadr.download_failure = "error")` to throw an error of
class `nflreadr_download_error` (failed download) or
`nflreadr_read_error` (unreadable file) instead, e.g. in scheduled jobs.
[`csv_from_url()`](https://nflreadr.nflverse.com/reference/csv_from_url.md)
always throws the error. Failures are not cached.

## Examples

``` r
# \donttest{
try({ # prevents CRAN errors
head(raw_from_url(
  "https://github.com/nflverse/nflverse-data/releases/download/test/combines.rds"
  ),
50)
})
#>  [1] 1f 8b 08 00 00 00 00 00 00 06 ec fd 49 8f 24 49 96 26 08 6a a3 6b a6 b2 02
#> [26] a8 1c ad aa 1c a0 0e 85 82 a1 d1 98 2e 0c ba 1c ee 1e 1e 91 19 3d 3d 13 a6
# }
```
