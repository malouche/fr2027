# fr2027

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24865572.svg)](https://doi.org/10.5281/zenodo.24865572)
[![R-CMD-check](https://github.com/malouche/fr2027/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/malouche/fr2027/actions/workflows/R-CMD-check.yaml)

**Understand the 2027 French presidential election, and make your own
comparisons, from R.** Where the race stands, how candidates compare,
what the polls say, who is rising, what could happen on election day,
and what would change if a candidate withdrew, with charts ready to
publish and the sources credited. In **English and French** (*version
française plus bas*).

For journalists, politicians’ teams, students, researchers and citizens.
First round 18 April 2027, run-off 2 May 2027. By [Dhafer
Malouche](https://dhafermalouche.netlify.app/).

## Try it in two minutes

``` r

install.packages("pak"); pak::pak("malouche/fr2027")   # restart R first if fr2027 is loaded

library(fr2027)
fr_tour()        # a guided tour on fictional demo data: nothing to download
```

Then with the real, weekly-updated data:

``` r

fr_update()                                # download the latest data
fr_snapshot()                              # the race at a glance
fr_compare(c("Le Pen", "Philippe"))        # two candidates side by side
fr_plot_forecast("win")                    # a chart ready to publish
fr_scenario(drop = "Retailleau")           # what if a candidate withdrew?
```

## What it looks like

*(Charts below use the package’s fictional demo data, so they never go
out of date. With
[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
you get the same charts for the real candidates.)*

| The chance of being elected | A scenario: what if a candidate drops out? |
|----|----|
| ![Bar chart of the chance of being elected](reference/figures/forecast-win.png) | ![Baseline and scenario compared](reference/figures/scenario.png) |
| **Polls and their average** | **Who is rising, and how fast?** |
| ![Polls and poll average over time](reference/figures/polls.png) | ![Speed of the poll average with intervals](reference/figures/trend.png) |

## Why use it

- **Made for comparison.** Name candidates as you would say them
  (`"Le Pen"`, `"melenchon"`), in any case, with or without accents.
- **Honest about uncertainty.** Intervals everywhere; moves are flagged
  *clear* only when they go beyond the polling noise.
- **Credit built in.** Every chart carries its source, licence and data
  date;
  [`fr_cite()`](https://malouche.github.io/fr2027/reference/fr_cite.md)
  gives the exact wording.
- **Fits your workflow.** Tidy data frames, ggplot2 charts, and exports
  for Excel (`fr_export(..., excel = TRUE)` opens directly in a French
  Excel).
- **Bilingual.** `fr_language("fr")` switches printouts, charts and
  messages.
- **Reproducible.** Pin a release by its date to rerun an analysis
  later.

The data come from the [FR2027 Electoral
Climate](https://fr2027-electoral-climate.netlify.app/) project
(published national polls, a poll average and a forecast, updated
weekly). Documentation: <https://malouche.github.io/fr2027/>.

The data are kept in R’s standard folder for package data; to keep them
where you choose, run `fr_data_dir("~/Documents/fr2027-data")` before
[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md).
With the demo data, name candidates `"A"` to `"K"` (or `cand_a` to
`cand_k`).

## What you can do

| Question | Function |
|----|----|
| Where does the race stand? | [`fr_snapshot()`](https://malouche.github.io/fr2027/reference/fr_snapshot.md) |
| How do two or more candidates compare? | [`fr_compare()`](https://malouche.github.io/fr2027/reference/fr_compare.md), then [`plot()`](https://rdrr.io/r/graphics/plot.default.html) |
| What do the polls say? | [`fr_polls()`](https://malouche.github.io/fr2027/reference/fr_polls.md), [`fr_poll_average()`](https://malouche.github.io/fr2027/reference/fr_poll_average.md), [`fr_plot_polls()`](https://malouche.github.io/fr2027/reference/fr_plot.md) |
| What could happen on election day? | [`fr_forecast()`](https://malouche.github.io/fr2027/reference/fr_forecast.md), [`fr_plot_forecast()`](https://malouche.github.io/fr2027/reference/fr_plot.md) |
| How has the forecast moved? | [`fr_forecast_history()`](https://malouche.github.io/fr2027/reference/fr_forecast_history.md), [`fr_plot_history()`](https://malouche.github.io/fr2027/reference/fr_plot.md) |
| Do the pollsters differ from each other? | [`fr_pollsters()`](https://malouche.github.io/fr2027/reference/fr_pollsters.md), then [`plot()`](https://rdrr.io/r/graphics/plot.default.html) |
| Who is rising or falling, and how fast? | [`fr_trend()`](https://malouche.github.io/fr2027/reference/fr_trend.md), then [`plot()`](https://rdrr.io/r/graphics/plot.default.html) |
| Where is public attention? (Wikipedia page views) | [`fr_attention()`](https://malouche.github.io/fr2027/reference/fr_attention.md), [`fr_plot_attention()`](https://malouche.github.io/fr2027/reference/fr_plot_attention.md) |
| Which run-offs are likely? | [`fr_runoff()`](https://malouche.github.io/fr2027/reference/fr_runoff.md), [`fr_plot_runoff()`](https://malouche.github.io/fr2027/reference/fr_plot.md) |
| What if…? (withdrawal, vote transfers, shift, given run-off) | [`fr_scenario()`](https://malouche.github.io/fr2027/reference/fr_scenario.md), then [`plot()`](https://rdrr.io/r/graphics/plot.default.html) |
| Save the results, credit the sources | [`fr_export()`](https://malouche.github.io/fr2027/reference/fr_export.md), [`fr_cite()`](https://malouche.github.io/fr2027/reference/fr_cite.md) |
| French or English output | `fr_language("fr")`, `fr_language("en")` |

Charts are ggplot2 objects in the candidates’ colours, with a caption
that credits the sources and gives the date of the data. Exports come
with a note on the sources and the licence; `excel = TRUE` writes the
format a French Excel opens directly.

## Scenarios

``` r

fr_scenario(drop = "Retailleau")                                   # a candidate does not run
fr_scenario(drop = "Retailleau",                                   # ... and where their votes go
            transfer = list(Retailleau = c(Philippe = 0.6, "Le Pen" = 0.3, other = 0.1)))
fr_scenario(shift = c("Le Pen" = -2))                              # 2 points less
fr_scenario(finalists = c("Le Pen", "Philippe"))                   # condition on a run-off pairing
```

A scenario is arithmetic on a joint sample of simulated election-day
results, not a new fit of the model. See
[`?fr_scenario`](https://malouche.github.io/fr2027/reference/fr_scenario.md)
for what that implies.

## Data and licences

[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
downloads the latest weekly release of
[malouche/fr2027-data](https://github.com/malouche/fr2027-data/releases),
one release per forecast date, licensed **CC BY-SA 4.0** because the
poll-level data come from Wikipedia. If you republish the data or a
table made from them, credit the project and the Wikipedia contributors
and keep the licence;
[`fr_cite()`](https://malouche.github.io/fr2027/reference/fr_cite.md)
gives the exact wording.

The package contains no prediction-market prices or market-based
estimates and no ACLED records (their terms do not allow it), and the
project publishes nothing during the legal poll-publication ban before
each round (loi n° 77-808 du 19 juillet 1977). Code: MIT.

To reproduce an analysis, use a fixed release (the tag is the forecast
date):

``` r

fr_update("https://github.com/malouche/fr2027-data/releases/download/2027-03-01")
```

------------------------------------------------------------------------

## En français

`fr2027` permet de suivre la présidentielle 2027 depuis R : où en est la
course, comment se comparent les candidats, ce que disent les sondages,
ce qui pourrait se passer le jour du vote, et ce qui changerait si un
candidat se retirait. Pour les journalistes, les étudiants, les
chercheurs et les citoyens. Par [Dhafer
Malouche](https://dhafermalouche.netlify.app/).

``` r

remotes::install_github("malouche/fr2027")
library(fr2027)
fr_tour(lang = "fr")                       # visite guidée, sur des données fictives
fr_language("fr")                          # sorties et graphiques en français
fr_data_dir("~/Documents/fr2027-donnees")  # facultatif : où garder les données
fr_update()                                # les dernières données
fr_snapshot()                              # la course en bref
fr_compare(c("Le Pen", "Philippe"))        # deux candidats côte à côte
fr_plot_forecast("win")                    # un graphique prêt à publier
fr_scenario(drop = "Retailleau")           # et si un candidat se retirait ?
fr_export(fr_compare(c("Le Pen", "Philippe")), "comparaison.csv", excel = TRUE)
fr_cite()                                  # comment citer les données
```

Les données sont sous licence CC BY-SA 4.0 (les sondages viennent de
Wikipédia) : en cas de republication, citez le projet et les
contributeurs de Wikipédia et conservez la licence. Le guide complet en
français : [Prise en
main](https://malouche.github.io/fr2027/articles/fr2027-fr.html).
