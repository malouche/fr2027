## Submission

This is a new submission (version 0.1.2).

## Test environments

* Ubuntu 24.04, R 4.6.2, `R CMD check --as-cran`
* GitHub Actions (R-CMD-check workflow): macOS and Windows (R release), Ubuntu
  24.04 (R-devel, R release and the previous release)

## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission (the maintainer is new on CRAN).

## Notes for the reviewer

* The package downloads published data tables (CSV and JSON files) from a
  public GitHub release, only when the user calls `fr_update()`. Nothing is
  downloaded when the package is loaded, and nothing is written outside the
  user's data folder (`tools::R_user_dir("fr2027", "cache")` by default, or a
  folder the user chooses with `fr_data_dir()`), except the files the user
  asks for with `fr_export()`.
* All examples, tests and vignettes run on a small synthetic data set shipped
  in `inst/extdata/demo` (fictional candidates, flagged as synthetic). They do
  not use the internet, and they write only to temporary folders.
* The data are licensed CC BY-SA 4.0 (poll tables compiled by Wikipedia
  contributors); the code is MIT. The package contains no market prices.
