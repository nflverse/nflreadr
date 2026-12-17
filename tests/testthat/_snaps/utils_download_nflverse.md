# nflverse_download() warns that arrow can't read hive rds files

    Code
      nflverse_download(pbp, file_type = "rds", use_hive = TRUE, .token = "")
    Condition
      Warning:
      `arrow::open_dataset()` can't read "rds" files, use `file_type = "parquet"` or "csv" with `use_hive = TRUE`.
      Warning:
      Could not find "pbp" in nflverse-data releases. Skipping.
      Error in `nflverse_download()`:
      ! No matching releases to download.

