# fetch_url() gives up after the last try or a permanent failure

    Code
      fetch_url("https://example.com/missing.rds")
    Message
      ! HTTP error 404 while downloading <https://example.com/missing.rds>.
      i Trying again in 1.3 second (2/3).
      ! HTTP error 404 while downloading <https://example.com/missing.rds>.
      i Trying again in 2.1 seconds (3/3).
    Condition
      Error:
      ! HTTP error 404 while downloading <https://example.com/missing.rds>.
      i Tried 3 times.

# download failures warn or error and are not cached

    Code
      failed <- rds_from_url(url)
    Condition
      Warning:
      HTTP error 503 while downloading <https://example.com/random.rds>.
      i Tried 1 time.
      i Set `options(nflreadr.download_failure = "error")` to throw an error instead.

# cache_message() informs only if both options allow it

    Code
      cache_message()
    Message
      Note: nflreadr caches (i.e., stores a saved version) data by default.
      If you expect different output try one of the following:
      i Restart your R Session or
      i Run `nflreadr::.clear_cache()`.
      To disable this warning, run `options(nflreadr.verbose = FALSE)` or add it to your .Rprofile
      This message is displayed once every 8 hours.

