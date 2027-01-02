# Pollsters: house effects, agreement and scatter

Compares the polling institutes. A *house effect* is how far an
institute sits above or below the average of all of them for a
candidate, once the timing of the polls is accounted for; it is flagged
as *clear* when its 90% interval excludes zero. The result also tells
whether the institutes agree on the order of the leaders, whether past
polls scattered more than chance alone would, and the latest poll of
each institute.

## Usage

``` r
fr_pollsters(candidate = NULL)

# S3 method for class 'fr_pollsters'
plot(x, n = 4, ...)
```

## Arguments

- candidate:

  Optional candidates (identifiers, names or short names) to keep in the
  house effects and the latest polls.

- x:

  A `fr_pollsters` object.

- n:

  Number of leading candidates to show (by place in the agreement table)
  when no candidate was chosen.

- ...:

  Ignored.

## Value

An object of class `fr_pollsters`: a list with the data frames `house`,
`agreement`, `dispersion` and `latest`. It prints as a short report and
has a [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method.

## Details

Derived from the published polls only (Wikipedia, CC BY-SA 4.0); it
needs the pollster tables of the data release, so run
[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
if you get a message that a table is missing.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo(), quiet = TRUE)
fr_pollsters()
#> !! DEMO DATA: fictional candidates and polls, not real results.
#> Pollsters: who differs from whom
#> 
#> House effects (points): clear differences from the average of all pollsters
#> ---------------------------------------------------------------------------
#>   Pollster        candidate  House effect  90% interval
#>   Beta Opinion    F          +0.7          0.4 to 0.9  
#>   Institut Alpha  A          +0.6          0.1 to 1.1  
#>   Epsilon Survey  J          +0.6          0.3 to 0.8  
#>   Epsilon Survey  I          +0.6          0.3 to 0.8  
#>   Epsilon Survey  B          -0.5          -0.9 to -0.1
#>   Epsilon Survey  A          -0.5          -1.0 to -0.0
#>   Beta Opinion    D          -0.5          -0.8 to -0.1
#>   Institut Alpha  C          -0.4          -0.8 to -0.0
#>   Institut Alpha  G          -0.4          -0.7 to -0.1
#>   Epsilon Survey  E          +0.4          0.1 to 0.7  
#>   Institut Alpha  J          -0.4          -0.6 to -0.1
#>   Delta Panel     I          +0.4          0.1 to 0.6  
#> 
#> Do pollsters agree on the order of the leaders? (Kendall's W: 1 = same order)
#> -----------------------------------------------------------------------------
#>   Place  candidate  Pollsters agreeing  W   
#>   1      A          100%                0.95
#>   2      B          100%                0.95
#>   3      C          100%                0.91
#>   4      D          80%                 0.91
#>   5      E          80%                 0.84
#> 
#> Do polls scatter more than chance alone would? Past elections, ratio of the actual gap to the expected one (1 = as expected)
#> ------------------------------------------------------------------------------
#> 2017: median ratio 1.1 (0.7 once house effects are removed)
#> 2022: median ratio 1.1 (0.7 once house effects are removed)
#> 
#> Latest poll of each pollster
#> ----------------------------
#> Institut Alpha (16 November 2026, n=1860): A 25%, B 19%, C 16%
#> Beta Opinion (19 November 2026, n=993): A 24%, B 17%, C 16%
#> Gamma Research (22 November 2026, n=1546): A 26%, C 20%, B 19%
#> Delta Panel (25 November 2026, n=1570): A 26%, B 20%, C 16%
#> Epsilon Survey (28 November 2026, n=1543): A 24%, B 19%, C 17%
#> 
#> Plot it: plot(x).
options(old)
```
