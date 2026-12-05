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
#> fr2027: fictional demo data loaded (candidates A to K, not real results; as of 30 November 2026). For a quick tour of the package: fr_tour(). For the real data: fr_update().
#> Stored in: /tmp/RtmpKxmbhM/fr2027_1b4e625c00d5 (choose another folder with fr_data_dir("...")).
fr_info()
#> !! DEMO DATA: fictional candidates and polls, not real results.
#>   fr2027                                             
#>   source          Fictional demo data                
#>   forecast as of  30 November 2026 (5 days ago)      
#>   retrieved       2026-12-05T14:48:49+0000           
#>   folder          /tmp/RtmpKxmbhM/fr2027_1b4e625c00d5
#>   scenarios       available                          
options(old)
```
