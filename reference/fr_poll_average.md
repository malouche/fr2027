# Poll average (state-space model)

Daily posterior mean, standard deviation and 90% interval of each
candidate's first-round support, from the project's poll measurement
model.

## Usage

``` r
fr_poll_average(candidate = NULL, since = NULL, until = NULL)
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

A data frame: `date`, `candidate_id`, `mean`, `sd`, `q05`, `q95`.
