# fr2027

[![R-CMD-check](https://github.com/malouche/fr2027/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/malouche/fr2027/actions/workflows/R-CMD-check.yaml)

Polls, forecasts and scenarios for the 2027 French presidential election
(first round 18 April 2027, run-off 2 May 2027), from the [FR2027
Electoral Climate](https://github.com/malouche/FR2027_ElectoralClimate)
project.

> **Status: development version (0.0.0.9000).** The real data are not
> public yet:
> [`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
> will download them once the first release is out at
> [fr2027-data](https://github.com/malouche/fr2027-data/releases). Until
> then, you can try everything on the synthetic demo data that ships
> with the package. Documentation: <https://malouche.github.io/fr2027/>.

## Installation

``` r

# install.packages("remotes")
remotes::install_github("malouche/fr2027")
```

## Try it on the demo data

``` r

library(fr2027)
fr_update(fr_demo())     # synthetic tables: fictional candidates cand_a ... cand_k
fr_scenario(drop = "cand_c")
```

The [Get
started](https://malouche.github.io/fr2027/articles/fr2027.html) article
walks through every function on these data.

`fr2027` is a client. It does not collect data or fit models. It
downloads the tables the project publishes into a local cache and gives
you functions to query them and to run what-if scenarios on the
simulated first round.

## One command to get everything up to date

``` r

library(fr2027)
fr_update()   # downloads the latest release of the published tables
fr_info()     # forecast as of ..., how old, scenarios available?
```

Run
[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
again whenever you want fresh numbers. It stages every file and replaces
the cache only if all required files arrived.

## Get the data

The examples below use the identifiers of the demo data (`cand_a` to
`cand_k`), so they run as they are after `fr_update(fr_demo())`. With
the real data,
[`fr_candidates()`](https://malouche.github.io/fr2027/reference/fr_candidates.md)
gives the identifiers to use.

``` r

fr_candidates()                                  # identifiers, names, parties, blocs
fr_polls(candidate = "cand_a", since = "2026-11-01")
fr_poll_average("cand_c")                        # daily state-space average with 90% interval
fr_forecast(target = "win", source = "polls")    # latest forecast
fr_forecast_history(candidate = "cand_b")
fr_runoff(polled = TRUE)                         # pairings and run-off win probabilities
fr_events()                                      # dated shocks
fr_sources()                                     # licences and attribution
```

## Pick scenarios

``` r

fr_scenario(drop = "cand_c")                                    # a candidate does not run
fr_scenario(drop = "cand_c",                                    # ... and where their votes go
            transfer = list(cand_c = c(cand_b = 0.3, cand_d = 0.5, other = 0.2)))
fr_scenario(shift = c(cand_a = -2))                             # 2 points less for cand_a
fr_scenario(finalists = c("cand_a", "cand_c"))                  # condition on a run-off pairing
plot(fr_scenario(drop = "cand_c"))
```

A scenario is arithmetic on a joint sample of simulated election-day
results. It is not a refit. Run-off win probabilities do not change when
you drop a candidate, and pairings the model has not covered use a
default (and a warning). See
[`?fr_scenario`](https://malouche.github.io/fr2027/reference/fr_scenario.md).

## Data source

By default
[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
downloads the latest release of
[malouche/fr2027-data](https://github.com/malouche/fr2027-data/releases),
one GitHub release per forecast date, licensed CC BY-SA 4.0. The
releases start when the project makes its derived data public; until
then
[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
stops with a message saying so and leaves the cache untouched.

To use something else, pass it to
[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
or set it once with `options(fr2027.source = ...)` or the
`FR2027_SOURCE` environment variable:

``` r

# a fixed release, to reproduce an analysis (the tag is the forecast date)
fr_update("https://github.com/malouche/fr2027-data/releases/download/2027-03-01")
# a local folder with the same files, e.g. the project's dashboard/data
fr_update("path/to/dashboard/data")
```

The scenario engine reads `simulation_sample.csv` and
`sample_meta.json`. The project pipeline now produces them:
`R/simulation_sample.R` writes the joint simulated first round at refit
time (`dashboard/R/refit_models.R`, stage `sample`), and the dashboard
export validates it and publishes it next to the other tables. The
sample is polls-only, core line-up, and is withheld during the poll
embargo like the forecasts.

## Licences

Code: MIT. Data come from several upstream sources with their own terms
(Wikipedia poll tables CC BY-SA 4.0; market-derived estimates only, no
prices; others).
[`fr_sources()`](https://malouche.github.io/fr2027/reference/fr_sources.md)
lists them. The package performs no embargo logic: it reflects what the
pipeline has already published, which applies the legal poll-publication
embargo.
