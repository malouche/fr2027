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
#> fr2027: fictional demo data loaded (candidates A to K, not real results; as of 30 November 2026). For a quick tour of the package: fr_tour(). For the real data: fr_update().
#> Stored in: /tmp/RtmpuGKWJZ/fr2027_demo_1b4b6dc05220 (choose another folder with fr_data_dir("...")).
fr_info()
#> !! DEMO DATA: fictional candidates and polls, not real results.
#>   fr2027                                                  
#>   source          Fictional demo data                     
#>   forecast as of  30 November 2026 (5 days ago)           
#>   retrieved       2026-12-05T05:51:58+0000                
#>   folder          /tmp/RtmpuGKWJZ/fr2027_demo_1b4b6dc05220
#>   scenarios       available                               
options(old)
```
