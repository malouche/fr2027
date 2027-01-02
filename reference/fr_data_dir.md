# Where the local copy of the data is kept

By default the data go to R's standard folder for package data on your
computer (`tools::R_user_dir("fr2027", "cache")`), so you do not have to
think about it. To keep them somewhere you choose, for example next to
your project or in a folder you back up, give a path: it is used for the
rest of the session, and
[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
then downloads into it.

## Usage

``` r
fr_data_dir(path = NULL)
```

## Arguments

- path:

  `NULL` (the default) returns the folder in use. A path sets it for the
  session; the folder is created if needed.

## Value

The folder in use (character); when `path` is given, the previous one,
invisibly.

## Details

To use that folder every time, put
`options(fr2027.cache = "your/folder")` in your `.Rprofile` (open it
with `usethis::edit_r_profile()`).

## Examples

``` r
fr_data_dir()                                  # where the data are now
#> [1] "/home/runner/.cache/R/fr2027"
old <- options("fr2027.cache")                 # remember the current setting
fr_data_dir(file.path(tempdir(), "fr2027-data"))
fr_update(fr_demo(), quiet = TRUE)
list.files(fr_data_dir())
#>  [1] "attention.csv"           "candidates.csv"         
#>  [3] "changes.csv"             "dynamics_chances.csv"   
#>  [5] "dynamics_speed.csv"      "dynamics_switch.csv"    
#>  [7] "events.csv"              "forecast_evolution.csv" 
#>  [9] "forecast_latest.csv"     "manifest.json"          
#> [11] "metadata.json"           "polls_average.csv"      
#> [13] "polls_observed.csv"      "pollster_agreement.csv" 
#> [15] "pollster_dispersion.csv" "pollster_house.csv"     
#> [17] "pollster_latest.csv"     "runoff_scenarios.csv"   
#> [19] "runoff_share.csv"        "sample_meta.json"       
#> [21] "simulation_sample.csv"  
options(old)                                   # back to the previous folder
```
