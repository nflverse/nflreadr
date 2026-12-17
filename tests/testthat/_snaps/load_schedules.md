# load_schedules

    Code
      load_schedules("2020")
    Condition
      Error in `load_schedules()`:
      ! is.numeric(seasons) is not TRUE

---

    Code
      load_schedules(2020, file_type = "qs")
    Condition
      Error in `load_schedules()`:
      ! `file_type` must be one of "rds", "csv", or "parquet", not "qs".

