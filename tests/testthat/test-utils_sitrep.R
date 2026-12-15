test_that("sitrep works", {
  skip_on_cran()
  nflreadr_sitrep <- .sitrep(c("nflreadr", "data.table"))
  expect_named(
    nflreadr_sitrep,
    c(
      "system_info",
      "installed",
      "dependencies",
      "package_options",
      "not_installed",
      "packages",
      "timestamp"
    )
  )
  expect_contains(nflreadr_sitrep$dependencies$package, c("cli", "curl"))

  xyz_sitrep <- .sitrep("xyz", recursive = FALSE)

  expect_all_equal(
    lengths(xyz_sitrep[c("installed", "dependencies", "package_options")]),
    0L
  )

  expect_output(
    print(nflreadr_sitrep),
    regexp = "System Info|R version |Running under|Packages|nflreadr \\("
  )
})

test_that(".sitrep_pkg_deps() lists dependencies and marks missing ones", {
  inst <- data.frame(
    Package = c("pkgA", "pkgB"),
    Version = c("1.0.0", "2.0.0"),
    Depends = NA_character_,
    Imports = c("pkgB", "pkgC"),
    LinkingTo = NA_character_,
    Suggests = NA_character_,
    Enhances = NA_character_
  )

  expect_equal(
    .sitrep_pkg_deps("pkgA", inst_pkgs = inst, recursive = TRUE),
    data.frame(package = c("pkgB", "pkgC"), version = c("2.0.0", "missing"))
  )
  expect_equal(
    .sitrep_pkg_deps("pkgA", inst_pkgs = inst, recursive = FALSE),
    data.frame(package = "pkgB", version = "2.0.0")
  )
})

test_that(".sitrep_pkg_status() flags packages behind CRAN or dev", {
  skip_if_offline()
  local_mocked_bindings(
    sitrep_available_packages = function(repos) {
      if (any(grepl("r-universe", repos))) {
        cbind(
          Package = c("pkgA", "pkgB", "pkgC"),
          Version = c("1.1.0.9000", "2.0.0.9001", "0.1.0")
        )
      } else {
        cbind(Package = c("pkgA", "pkgB"), Version = c("1.1.0", "2.0.0"))
      }
    }
  )
  inst <- data.frame(
    Package = c("pkgA", "pkgB", "pkgC"),
    Version = c("1.0.0", "2.0.0", "0.1.0")
  )

  expect_equal(
    .sitrep_pkg_status(
      c("pkgA", "pkgB", "pkgC"),
      inst_pkgs = inst,
      check_latest = TRUE
    ),
    data.frame(
      package = c("pkgA", "pkgB", "pkgC"),
      installed = c("1.0.0", "2.0.0", "0.1.0"),
      cran = c("1.1.0", "2.0.0", NA),
      dev = c("1.1.0.9000", "2.0.0.9001", "0.1.0"),
      behind = c("cran;dev", "dev", "")
    )
  )
})

test_that(".sitrep_pkg_opts() redacts paths and tokens", {
  withr::local_options(
    nflreadr.download_path = "/home/me/data",
    nflreadr.gh_token = "secret",
    nflreadr.verbose = TRUE
  )
  opt_names <- c(
    "nflreadr.download_path",
    "nflreadr.gh_token",
    "nflreadr.verbose"
  )
  redacted <- "{redacted, use redact_path = FALSE to show}"

  expect_equal(
    .sitrep_pkg_opts("nflreadr")[opt_names],
    list(
      nflreadr.download_path = redacted,
      nflreadr.gh_token = redacted,
      nflreadr.verbose = TRUE
    )
  )
  expect_equal(
    .sitrep_pkg_opts("nflreadr", redact_path = FALSE)[opt_names],
    list(
      nflreadr.download_path = "/home/me/data",
      nflreadr.gh_token = "secret",
      nflreadr.verbose = TRUE
    )
  )
})

test_that("nflverse_sitrep objects print all sections", {
  sitrep <- structure(
    list(
      system_info = list(
        r_version = "R version 4.5.0 (2025-04-11)",
        os_version = "macOS Sequoia 15.0"
      ),
      installed = data.frame(
        package = "nflreadr",
        installed = "1.5.1",
        cran = "1.5.1",
        dev = "1.5.1.9003",
        behind = "dev"
      ),
      dependencies = data.frame(
        package = c("cli", "curl", "data.table", "glue"),
        version = c("3.6.5", "7.0.0", "1.17.8", "1.8.0")
      ),
      package_options = list(nflreadr.verbose = TRUE),
      not_installed = "nflfastR",
      packages = c("nflreadr", "nflfastR"),
      timestamp = as.POSIXct("2026-12-15 12:00:00", tz = "UTC")
    ),
    class = c("nflverse_sitrep", "list")
  )
  expect_snapshot(print(sitrep))

  sitrep$package_options <- list()
  sitrep$dependencies <- list()
  sitrep$not_installed <- list()
  expect_snapshot(print(sitrep))
})
