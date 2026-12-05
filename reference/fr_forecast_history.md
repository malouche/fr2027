# Forecast history

Daily first-round share and the probabilities of finishing first,
reaching the run-off and winning, since October 2025.

## Usage

``` r
fr_forecast_history(candidate = NULL, since = NULL, until = NULL)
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

## Value

A data frame.
