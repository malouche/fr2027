## Submission

This is a new submission (version 0.1.0).

## Test environments

* macOS Sequoia, R 4.6.1 (local), `R CMD check --as-cran`
* GitHub Actions (R-CMD-check workflow): macOS, Windows and Ubuntu, R release
  and R-devel / oldrel where configured

## R CMD check results

0 errors | 0 warnings | 1 note

* NEW SUBMISSION (the maintainer is new on CRAN).

## Notes for the reviewer

* The package downloads published data tables (CSV and JSON files) from a
  public GitHub release, only when the user calls `fr_update()`. Nothing is
  downloaded when the package is loaded, and nothing is written outside the
  user's data folder (`tools::R_user_dir("fr2027", "cache")` by default, or a
  folder the user chooses with `fr_data_dir()`).
* All examples, tests and vignettes run on a small synthetic data set shipped
  in `inst/extdata/demo` (fictional candidates, flagged as synthetic). They do
  not use the internet.
* The data are licensed CC BY-SA 4.0 (poll tables compiled by Wikipedia
  contributors); the code is MIT. The package contains no market prices.
