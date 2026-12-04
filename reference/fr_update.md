# Download (or copy) the latest published tables into the local cache

This is the one command that brings everything up to date. It stages
every file first and only replaces the cache when all required files
arrived, so a failed update never leaves a half-updated cache.

## Usage

``` r
fr_update(source = NULL, quiet = FALSE)
```

## Arguments

- source:

  A folder (for example the `dashboard/data` folder of the project
  repository) or the base URL of a web location serving the same files.
  `NULL` uses `options(fr2027.source)`, then the `FR2027_SOURCE`
  environment variable, then the latest release at
  `https://github.com/malouche/fr2027-data/releases/latest/download`.

- quiet:

  Suppress the progress message.

## Value

Invisibly, the paths of the files now in the cache.

## Details

The package does not re-run collectors or models: the data are as fresh
as the last export of the FR2027 pipeline. See
[`fr_info()`](https://malouche.github.io/fr2027/reference/fr_info.md)
for the as-of date.

By default the tables come from the latest release of the project's data
repository, <https://github.com/malouche/fr2027-data/releases>. To keep
a fixed version, point `source` at one release:
`"https://github.com/malouche/fr2027-data/releases/download/<tag>"`,
where the tag is the forecast date.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo())    # the synthetic demo data; fr_update() gets the real data
#> fr2027: 11 files from /home/runner/work/_temp/Library/fr2027/extdata/demo; forecast as of 2026-11-30
fr_info()
#> fr2027 data
#>   source        /home/runner/work/_temp/Library/fr2027/extdata/demo
#>   forecast as of 2026-11-30 (4 days ago)
#>   retrieved     2026-12-04T06:01:36+0000
#>   scenarios     available
options(old)
```
