# Synthetic demo data shipped with the package

The path of a folder of synthetic tables with the same layout as the
real export: fictional candidates (`cand_a` to `cand_k`), pollsters and
events. Use it to try the package, run the examples and build the
vignette without the real data. Nothing in it is a real poll or
forecast.

## Usage

``` r
fr_demo()
```

## Value

A path (character), to pass to
[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md).

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_demo_"))
fr_update(fr_demo())
#> fr2027: 11 files from /home/runner/work/_temp/Library/fr2027/extdata/demo; forecast as of 2026-11-30
fr_info()
#> fr2027 data
#>   source        /home/runner/work/_temp/Library/fr2027/extdata/demo
#>   forecast as of 2026-11-30 (4 days ago)
#>   retrieved     2026-12-04T06:01:35+0000
#>   scenarios     available
options(old)
```
