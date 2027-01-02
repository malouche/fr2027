# Chart of public attention

The 7-day average of the daily views of each candidate's French
Wikipedia article, as a ready-to-publish chart.

## Usage

``` r
fr_plot_attention(candidate = NULL, since = NULL, until = NULL, n = 6)
```

## Arguments

- candidate:

  Optional vector of candidates: identifiers (`"lepen_marine"`), names
  (`"Marine Le Pen"`) or short names (`"Le Pen"`), in any case, with or
  without accents. An unambiguous part of a name also works
  (`"melenchon"`).

- since, until:

  Optional dates (`Date` or `"YYYY-MM-DD"`) bounding the fieldwork end
  date.

- n:

  Number of candidates to show (the most viewed) when `candidate` is not
  given.

## Value

A `ggplot` object.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo(), quiet = TRUE)
fr_plot_attention()

options(old)
```
