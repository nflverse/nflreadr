# A minimal curl response as curl::curl_fetch_memory() returns it
fake_response <- function(status, headers = character()) {
  head <- paste0(
    c(paste("HTTP/1.1", status), headers, "", ""),
    collapse = "\r\n"
  )
  list(status_code = status, headers = charToRaw(head), content = raw())
}

# Mock curl_fetch() to return `responses` one after the other and
# nflreadr_sleep() to record the delays. Returns an environment with the
# number of `calls`, the `delays` and the last `path`.
local_fake_downloads <- function(responses, env = parent.frame()) {
  state <- new.env()
  state$calls <- 0
  state$delays <- numeric()
  local_mocked_bindings(
    curl_fetch = function(url, path = NULL) {
      state$calls <- state$calls + 1
      state$path <- path
      resp <- responses[[min(state$calls, length(responses))]]
      if (is.function(resp)) resp(path) else resp
    },
    nflreadr_sleep = function(seconds) {
      state$delays <- c(state$delays, seconds)
    },
    .env = env
  )
  state
}
