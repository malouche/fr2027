# Latest forecast

One row per candidate, target and source for the most recent forecast
date.

## Usage

``` r
fr_forecast(target = NULL, source = NULL, candidate = NULL)
```

## Arguments

- target:

  One or more of `"share"` (first-round vote share, %), `"first"`
  (probability of finishing first), `"qualify"` (probability of reaching
  the run-off) and `"win"` (probability of being elected).

- source:

  One or more of `"polls"`, `"markets"`, `"pool"`. Market-based rows are
  model-derived beliefs, never raw prices.

- candidate:

  Optional vector of candidates: identifiers (`"lepen_marine"`), names
  (`"Marine Le Pen"`) or short names (`"Le Pen"`), in any case, with or
  without accents. An unambiguous part of a name also works
  (`"melenchon"`).

## Value

A data frame with `value` and, when available, `sd` and quantiles.
