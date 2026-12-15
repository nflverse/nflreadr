# CRAN notes tests whose CPU time is over 2.5 times their elapsed time, so
# limit data.table to 2 threads.
old_dt_threads <- data.table::setDTthreads(2)
withr::defer(data.table::setDTthreads(old_dt_threads), teardown_env())
