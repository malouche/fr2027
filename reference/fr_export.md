# Save results as CSV files, with the credit line the licence requires

Writes a data frame, or every table of a comparison, scenario or
snapshot, to CSV, and next to it a short text file (`..._README.txt`, or
`..._LISEZMOI.txt` in French) that says where the data come from, their
date and their licence. The data are licensed CC BY-SA 4.0: if you
republish them, or a table made from them, keep that credit and that
licence.

## Usage

``` r
fr_export(x, file, excel = FALSE)
```

## Arguments

- x:

  A data frame (for example from
  [`fr_polls()`](https://malouche.github.io/fr2027/reference/fr_polls.md)
  or
  [`fr_forecast()`](https://malouche.github.io/fr2027/reference/fr_forecast.md)),
  or the result of
  [`fr_compare()`](https://malouche.github.io/fr2027/reference/fr_compare.md),
  [`fr_scenario()`](https://malouche.github.io/fr2027/reference/fr_scenario.md)
  or
  [`fr_snapshot()`](https://malouche.github.io/fr2027/reference/fr_snapshot.md).

- file:

  Path of the CSV file. For a result made of several tables, one file
  per table is written, named `<file>_<table>.csv`.

- excel:

  If `TRUE`, write the format a French Excel opens directly: semicolon
  separator, decimal comma, UTF-8 with a byte-order mark.

## Value

Invisibly, the paths of the files written.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo(), quiet = TRUE)     # fictional demo data
f <- file.path(tempdir(), "forecast.csv")
fr_export(fr_forecast(target = "win", source = "polls"), f)
#> fr2027: wrote forecast.csv, forecast_README.txt
fr_export(fr_compare(c("cand_a", "cand_b")), file.path(tempdir(), "a_vs_b.csv"), excel = TRUE)
#> fr2027: wrote a_vs_b_today.csv, a_vs_b_polls.csv, a_vs_b_forecast.csv, a_vs_b_head_to_head.csv, a_vs_b_runoff.csv, a_vs_b_README.txt
options(old)
```
