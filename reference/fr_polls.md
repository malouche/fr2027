# National first-round voting-intention polls

One row per poll wave, hypothesis and candidate (long format). Source:
the Wikipedia poll tables (CC BY-SA 4.0), see
[`fr_sources()`](https://malouche.github.io/fr2027/reference/fr_sources.md).

## Usage

``` r
fr_polls(candidate = NULL, pollster = NULL, since = NULL, until = NULL)
```

## Arguments

- candidate:

  Optional vector of candidates: identifiers (`"lepen_marine"`), names
  (`"Marine Le Pen"`) or short names (`"Le Pen"`), in any case, with or
  without accents. An unambiguous part of a name also works
  (`"melenchon"`).

- pollster:

  Optional vector of pollster names.

- since, until:

  Optional dates (`Date` or `"YYYY-MM-DD"`) bounding the fieldwork end
  date.

## Value

A data frame with `fieldwork_end`, `pollster`, `sample_size`, `wave_id`,
`hypothesis_id`, `candidate_id`, `share` (%).
