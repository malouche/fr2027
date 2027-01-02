# Changelog

## fr2027 0.1.2

- The examples of
  [`fr_attention()`](https://malouche.github.io/fr2027/reference/fr_attention.md),
  [`fr_plot_attention()`](https://malouche.github.io/fr2027/reference/fr_plot_attention.md),
  [`fr_pollsters()`](https://malouche.github.io/fr2027/reference/fr_pollsters.md)
  and
  [`fr_trend()`](https://malouche.github.io/fr2027/reference/fr_trend.md)
  now work in a temporary folder. Before, running one of them (for
  instance with `example(fr_trend)`) replaced the real data on your
  computer with the fictional demo data; if that happened, run
  [`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
  again.
- The example of
  [`fr_data_dir()`](https://malouche.github.io/fr2027/reference/fr_data_dir.md)
  and the tests no longer create the default data folder.

## fr2027 0.1.1

- [`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
  now says which data the package holds (forecast date), when the next
  weekly release is expected, how to keep the data in another folder and
  how to switch language, and prints the version and date of the
  installed package, the address of the project’s website and
  copy-and-paste examples (candidate identifiers, comparison, charts,
  scenario), and the links to the guide (vignette) in the language in
  use and to the package website.

## fr2027 0.1.0

### For readers, in French or English

- [`fr_pollsters()`](https://malouche.github.io/fr2027/reference/fr_pollsters.md):
  house effects of each pollster (only the clear ones are listed),
  whether pollsters agree on the order of the leaders, whether past
  polls scattered more than chance, and each pollster’s latest poll;
  with a [`plot()`](https://rdrr.io/r/graphics/plot.default.html).

- [`fr_trend()`](https://malouche.github.io/fr2027/reference/fr_trend.md):
  speed of the poll average in points per week with its interval,
  chances moving faster than usual, 7/14/30-day changes (clear or not),
  and whether the order of two neighbours could still flip; with a
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html).

- [`fr_attention()`](https://malouche.github.io/fr2027/reference/fr_attention.md)
  and
  [`fr_plot_attention()`](https://malouche.github.io/fr2027/reference/fr_plot_attention.md):
  daily Wikipedia page views of the candidates (CC0), as observed
  counts, not a poll.

- These need the new tables of the data release. An older local copy
  keeps working; the new functions then ask you to run
  [`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md).

- The first data release is published at
  <https://github.com/malouche/fr2027-data/releases>:
  [`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
  with no argument downloads it (polls model only, no market estimates).

- [`fr_tour()`](https://malouche.github.io/fr2027/reference/fr_tour.md)
  uses the real data when they are already on your computer (read only),
  and the fictional demo otherwise.

- [`fr_tour()`](https://malouche.github.io/fr2027/reference/fr_tour.md):
  a quick tour of the main features on the demo data, step by step, on a
  temporary copy that leaves your own data alone.

- `fr_data_dir("path")` chooses the folder where the data are kept.
  [`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
  now says what it loaded (demo or real data) and where, and warns when
  demo data replace real data;
  [`fr_info()`](https://malouche.github.io/fr2027/reference/fr_info.md)
  prints in the chosen language.

- [`fr_language()`](https://malouche.github.io/fr2027/reference/fr_language.md)
  switches printouts, chart labels and messages between French and
  English. Numbers and dates follow the language (`25,6 %`,
  `3 décembre 2026`) whatever the computer’s locale; returned tables
  keep the same column names in both languages.

- [`fr_snapshot()`](https://malouche.github.io/fr2027/reference/fr_snapshot.md):
  the race at a glance (forecast for the leading candidates, most likely
  run-off, movers, recent polls).

- [`fr_compare()`](https://malouche.github.io/fr2027/reference/fr_compare.md):
  two or more candidates side by side: poll average today and its
  change, recent polls, election-day forecast, how often one finishes
  ahead of the other in the simulated first round, and their run-off.

- Charts ready to publish, as ggplot2 objects in the candidates’ colours
  with a caption that credits the sources:
  [`fr_plot_polls()`](https://malouche.github.io/fr2027/reference/fr_plot.md),
  [`fr_plot_forecast()`](https://malouche.github.io/fr2027/reference/fr_plot.md),
  [`fr_plot_history()`](https://malouche.github.io/fr2027/reference/fr_plot.md),
  [`fr_plot_runoff()`](https://malouche.github.io/fr2027/reference/fr_plot.md),
  and [`plot()`](https://rdrr.io/r/graphics/plot.default.html) for
  comparisons and scenarios. With the demo data, charts and printouts
  say the data are fictional.

- [`fr_export()`](https://malouche.github.io/fr2027/reference/fr_export.md)
  writes CSV files (optionally in the format a French Excel opens) with
  a note on the sources and the licence;
  [`fr_cite()`](https://malouche.github.io/fr2027/reference/fr_cite.md)
  gives the reference, the credit line and what the licence asks.

- Candidates can be named by identifier, name or short name, in any
  case, with or without accents, in every function.

- French guide (“Prise en main”) next to the English one.

- ggplot2 is now a dependency.

### Earlier in this version

- First development version:
  [`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md),
  the query functions and the
  [`fr_scenario()`](https://malouche.github.io/fr2027/reference/fr_scenario.md)
  engine.
- [`fr_demo()`](https://malouche.github.io/fr2027/reference/fr_demo.md)
  gives synthetic demo data (fictional candidates) for trying the
  package, the examples, the vignette and the tests.
- “Getting started” vignette and pkgdown site.
- [`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
  with no source downloads the latest release of
  <https://github.com/malouche/fr2027-data>. If nothing can be
  downloaded (no release yet, or offline) it says so and leaves the
  cache unchanged.
