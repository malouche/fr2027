# How to cite and credit the data

The reference of the data release in your cache, the licence and what it
asks of you, the credit line to put under a chart, and the reference of
the package, in the language set by
[`fr_language()`](https://malouche.github.io/fr2027/reference/fr_language.md).

## Usage

``` r
fr_cite()
```

## Value

An object of class `fr_cite` (a character vector), printed as text.
[`format()`](https://rdrr.io/r/base/format.html) gives the lines.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo(), quiet = TRUE)
fr_cite()
#> How to cite and credit these data
#> 
#> !! These are the package's fictional demo data: do not publish them as results.
#> 
#> Malouche, D. (2026). FR2027 Electoral Climate: published data, release of 2026-11-30.
#> https://github.com/malouche/fr2027-data
#> 
#> Poll data compiled by Wikipedia contributors (pages on the polls for the 2027 French
#> presidential election).
#> 
#> Licence: CC BY-SA 4.0 (https://creativecommons.org/licenses/by-sa/4.0/). If you republish
#> the data or a table made from them, credit the project and the Wikipedia contributors,
#> and share it under the same licence.
#> 
#> For a chart: "Source: FR2027 Electoral Climate project (D. Malouche), polls compiled by
#> Wikipedia, CC BY-SA 4.0, data as of 30 November 2026."
#> 
#> The polls are published under French law (loi n° 77-808 of 19 July 1977): no poll-based
#> figure may be published during the ban before each round.
#> 
#> R package: Malouche, D. fr2027: polls, forecasts and scenarios for the 2027 French
#> presidential election. https://malouche.github.io/fr2027/
options(old)
```
