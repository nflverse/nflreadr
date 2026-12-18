# NA

## This package

nflreadr downloads nflverse data. It builds no data itself: nearly all
data are release assets of `nflverse/nflverse-data`, built and uploaded
by GitHub Actions workflows in other nflverse repos. Wrong values in the
data are fixed in the repo that builds them, not here.

### Loaders (`load_*()`)

- A loader builds the release asset URL, checks `seasons` (and
  `file_type` with
  [`rlang::arg_match0()`](https://rlang.r-lib.org/reference/arg_match.html)),
  and calls `load_from_url(url, seasons = seasons, nflverse = TRUE)`.
  Follow the existing loaders (e.g. `R/load_officials.R`) for a new one.
- [`load_from_url()`](https://nflreadr.nflverse.com/reference/load_from_url.md)
  reads with
  [`rds_from_url()`](https://nflreadr.nflverse.com/reference/rds_from_url.md),
  [`csv_from_url()`](https://nflreadr.nflverse.com/reference/csv_from_url.md),
  [`parquet_from_url()`](https://nflreadr.nflverse.com/reference/parquet_from_url.md)
  and
  [`raw_from_url()`](https://nflreadr.nflverse.com/reference/raw_from_url.md).
  They download with `fetch_url()`, which retries transient failures.
  Each calls an internal `fetch_*()` function (`fetch_rds()` etc.) that
  throws an error on failure. `.onLoad()` in `R/zzz.R` replaces the
  `fetch_*()` functions with memoised versions (cached for one day,
  `options(nflreadr.cache)`), so keep their names and signatures. Errors
  are not cached; the exported function turns them into a warning unless
  `options(nflreadr.download_failure = "error")`. When you check a
  change of the data with `devtools::load_all()`, clear the cache with
  [`clear_cache()`](https://nflreadr.nflverse.com/reference/clear_cache.md)
  (or start a new session) to avoid getting the cached result.
- Loaders return `nflverse_data` objects
  (`R/utils_nflverse_data_class.R`) and keep the data’s attributes
  (`nflverse_timestamp`, `nflverse_type`).
- Examples of loaders start with `\dontshow{.for_cran()}` and wrap the
  code in `\donttest{try({ ... })}`, because they need the network.
- nflreadpy (`nflverse/nflreadpy`) is the Python port. If you change the
  user-facing behavior of a loader, tell the user that nflreadpy may
  need the same change.

### Data dictionaries

The dictionaries are CSV/JSON files in `data-raw/` and are served as
package data. The web version is
<https://nflverse.github.io/dictionary/>, built from its own source in
`nflverse/dictionary`: make changes there too. Read `data-raw/readme.md`
before changing or adding one: after editing a file, rebuild the package
data with the matching chunk of `data-raw/build_data_dictionaries.R`,
and a new dictionary also needs a topic in `R/data.R`.

`team_abbr_mapping` and `player_name_mapping` are built by
`data-raw/build_teamplayer_mappings.R` (player names from
`data-raw/clean_player_names.csv`). nflreadpy uses them too: after a
change, tell the user to export them with
`data-raw/data_export_for_nflreadpy.R`.

### Tests

Most tests download real data and are skipped on CRAN and offline
(`skip_on_cran()`, `skip_if_offline("github.com")`). A failure can come
from a change of the remote data, not the code: check the data before
you change a test.

## Package development

### Key commands

(All these functions have been optimized for agentic use, so they can be
called directly without other arguments.)

``` r

# Executing code
devtools::load_all()
code

# Tests
devtools::test() # all tests
devtools::test(filter = "^{name}") # tests for files starting with {name}
devtools::test_active_file("R/{name}.R") # tests for R/{name}.R
devtools::test_active_file("R/{name}.R", desc = 'blah') # single test with exact description "blah" (no regexp)

# Test coverage
devtools::test_coverage() # all files
devtools::test_coverage_active_file("R/{name}.R") # coverage for R/{name}.R from tests in tests/testthat/test-{name}.R

# Documentation
devtools::document() # redocument package
pkgdown::check_pkgdown() # check website

# Run complete R CMD check
devtools::check()
```

While developing, run only the tests of the R files you change
(`devtools::test_active_file()`, or `devtools::test(filter = ...)` for
several files). Run the full suite with `devtools::test()` before you
push (see Git). The suite runs in parallel when the environment variable
`TESTTHAT_PARALLEL=true` is set, as on CI; set it locally too (e.g. with
[`Sys.setenv()`](https://rdrr.io/r/base/Sys.setenv.html) in a project
`.Rprofile`), because the network-bound suite takes over a minute
serially. Don’t use `Config/testthat/parallel` in `DESCRIPTION` instead:
it would also apply on CRAN, where the CPU time of the worker processes
can trigger the CPU time to elapsed NOTE.

### Running R

There are three possible ways to run code, listed in rough order of
desirability:

- If you’re running inside Posit Assistant or otherwise have an
  `executeCode()` tool available, use it to run code in a session that
  the user can also interact with.

- Otherwise, if an R REPL (e.g. `mcp__r__repl` or `btw::run_r`) is
  available, use that. Note that `mcp__r__repl` uses a sandbox that
  blocks network requests and reads/writes outside of the current
  directory.

- Otherwise, use `Rscript -e "code"`. On Windows, `Rscript -e` can
  segfault on multiline or complex code; in that case, write it to a
  temporary `.R` file and run `Rscript path/to/file.R`.

### Code style

- Follow the tidyverse style guide
- Always run `air format .` after generating code. (air is bundled with
  Positron so look there if you can’t otherwise find it.)
- Run `jarl check` on the files you have created. (notify the user if it
  isn’t available on the local machine)
- Use the base pipe operator (`|>`), not the magrittr pipe (`%>%`).
- Use `\() ...` for single-line anonymous functions. For all other
  cases, use `function() {...}`.

### Test style

- Tests for `R/{name}.R` go in `tests/testthat/test-{name}.R`.
- New behavior needs a test only if no existing test would fail when it
  breaks. Check first: the functions of `R/{name}.R` are tested in
  `test-{name}.R`.
- Extend an existing test of the same function before adding a new one,
  and put a new test next to similar ones. Write one test per behavior,
  not one per edge case or bug fix.
- Don’t compute the expected value with the formula of the code under
  test (the test passes even if the formula is wrong). Use known values
  or properties (ordering, bounds, invariants).
- Strive to keep your tests minimal with few comments.
- Never put code in a `test-{name}.R` file outside of a `test_that()`
  block. Instead, use `tests/testthat/helpers.R` or
  `tests/testthat/helper-{name}.R`.
- Avoid `expect_true()` and `expect_false()` in favor of a specific
  expectation with a better failure message. A few expectations in newer
  releases that you might not know about are `expect_all_true()`,
  `expect_all_equal()`, and `expect_r6_class()`.
- When testing errors and warnings:
  - Only use `expect_error()` or `expect_warning()` if the error or
    warning has a known class.
  - Generally, prefer `expect_snapshot(error = TRUE)` for errors and
    `expect_snapshot()` for warnings because these allow the user to
    review the full text of the output.
- Avoid the `.package` argument to `local_mocked_bindings()`; this
  modifies the namespace of another package, which is not good practice.
  Instead create a mockable version of the function in the current
  package. See `?local_mocked_bindings` for more details.

### Documentation

- Every user-facing function should be exported and have roxygen2
  documentation.
- Internal functions should not have roxygen documentation.
- Wrap roxygen2 comments to 80 characters.
- Whenever you add a new (non-internal) documentation topic, also add
  the topic to `pkgdown/_pkgdown.yml`.
- Always re-document the package after changing a roxygen2 comment.
- Use
  [`pkgdown::check_pkgdown()`](https://pkgdown.r-lib.org/reference/check_pkgdown.html)
  to check that all topics are included in the reference index.

### `NEWS.md`

- Every user-facing change should be given a bullet in `NEWS.md`.
- Changes that shouldn’t get a bullet:
  - Small documentation changes.
  - Internal refactorings.
  - Fixes to bugs introduced in the current dev version.
- Each bullet should briefly describe the change to the end user and
  mention the related issue in parentheses.
- A bullet can consist of multiple sentences but should not contain any
  newlines (i.e. DO NOT line wrap).
- If the change is related to a function, put the name of the function
  early in the bullet.
- If the change is related to an issue, include the issue number in
  parentheses.
- Only include a GitHub username if the PR was created by someone who
  isn’t an author.
- Order bullets alphabetically by function name. Put all bullets that
  don’t mention function names at the beginning.

## Specialized skills

This project uses skills from
[posit-dev/skills](https://github.com/posit-dev/skills). Claude Code
offers to install them from `.claude/settings.json` when the folder is
trusted. Other agents install them with
`npx skills add posit-dev/skills --skill <name>`. If a skill named below
isn’t available, tell the user how to install it instead of working
without it.

- Writing or changing tests? Use the `r-testthat` skill (the test style
  above takes precedence).
- Deprecating, superseding or renaming a function or argument? Use the
  `r-lifecycle` skill.
- Writing messages, warnings or errors with cli? Use the `r-cli` skill.
- Adding input checking to an existing function or writing a new
  exported function? Read `usethis::learn_tidy_skill("arg-checking")`.
- Preparing a CRAN release or checking CRAN results? Use the
  `create-release-checklist`, `r-cran-extrachecks` and `r-cran-status`
  skills.
- Reviewing a change? Use the `critical-code-reviewer` skill, and the
  `review-testing` skill for its tests.
- Creating a PR or addressing review comments? Use the `pr-create`,
  `pr-threads-address` and `pr-threads-resolve` skills.

## Git

- If the user asks you to commit, use markdown in the commit message,
  and don’t line wrap.
- If the commit fixes an issue, include `Fixes #num.` on its own line.
- If a change is user-facing (it gets a `NEWS.md` bullet), bump the
  development version in `DESCRIPTION` in the same PR (e.g. `1.5.1.9002`
  to `1.5.1.9003`, with `usethis::use_version("dev")`), so users can
  tell from `packageVersion("nflreadr")` whether they have the change.
- Only push when the user explicitly requests it, and run the full test
  suite (`devtools::test()`) first. Don’t push if a test fails, unless
  the user decides so.

## Writing

- Use sentence case for headings.
- Use US English.

### Proofreading

If the user asks you to proofread a file, act as an expert proofreader
and editor with a deep understanding of clear, engaging, and
well-structured writing.

Work paragraph by paragraph, always starting by making a TODO list that
includes individual items for each top-level section.

Fix spelling, grammar, and other minor problems without asking the user.
Label any unclear, confusing, or ambiguous sentences with a FIXME
comment.

Only report what you have changed.
