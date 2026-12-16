# raw_from_url() and parquet_from_url() warn on failure

    Code
      raw <- raw_from_url(file_url("missing.rds"))
    Condition
      Warning:
      Failed to retrieve data from <file://<tempdir>/missing.rds>
    Code
      missing <- parquet_from_url(file_url("missing.parquet"))
    Condition
      Warning:
      Failed to retrieve data from <file://<tempdir>/missing.parquet>
    Code
      broken <- parquet_from_url(file_url("broken.parquet"))
    Condition
      Warning:
      Failed to parse file with `arrow::read_parquet()` from <file://<tempdir>/broken.parquet>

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

