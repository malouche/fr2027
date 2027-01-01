# fr2027 0.1.2

* The examples of `fr_attention()`, `fr_plot_attention()`, `fr_pollsters()` and
  `fr_trend()` now work in a temporary folder. Before, running one of them (for
  instance with `example(fr_trend)`) replaced the real data on your computer
  with the fictional demo data; if that happened, run `fr_update()` again.
* The example of `fr_data_dir()` and the tests no longer create the default
  data folder.

# fr2027 0.1.1

* `fr_update()` now says which data the package holds (forecast date), when the
  next weekly release is expected, how to keep the data in another folder and
  how to switch language, and prints the version and date of the installed
  package, the address of the project's website and copy-and-paste examples
  (candidate identifiers, comparison, charts, scenario), and the links to the
  guide (vignette) in the language in use and to the package website.

# fr2027 0.1.0

## For readers, in French or English

* `fr_pollsters()`: house effects of each pollster (only the clear ones are
  listed), whether pollsters agree on the order of the leaders, whether past
  polls scattered more than chance, and each pollster's latest poll; with a
  `plot()`.
* `fr_trend()`: speed of the poll average in points per week with its interval,
  chances moving faster than usual, 7/14/30-day changes (clear or not), and
  whether the order of two neighbours could still flip; with a `plot()`.
* `fr_attention()` and `fr_plot_attention()`: daily Wikipedia page views of the
  candidates (CC0), as observed counts, not a poll.
* These need the new tables of the data release. An older local copy keeps
  working; the new functions then ask you to run `fr_update()`.

* The first data release is published at
  <https://github.com/malouche/fr2027-data/releases>: `fr_update()` with no
  argument downloads it (polls model only, no market estimates).
* `fr_tour()` uses the real data when they are already on your computer
  (read only), and the fictional demo otherwise.
* `fr_tour()`: a quick tour of the main features on the demo data, step by
  step, on a temporary copy that leaves your own data alone.
* `fr_data_dir("path")` chooses the folder where the data are kept.
  `fr_update()` now says what it loaded (demo or real data) and where, and
  warns when demo data replace real data; `fr_info()` prints in the chosen
  language.
* `fr_language()` switches printouts, chart labels and messages between French
  and English. Numbers and dates follow the language (`25,6 %`, `3 décembre
  2026`) whatever the computer's locale; returned tables keep the same column
  names in both languages.
* `fr_snapshot()`: the race at a glance (forecast for the leading candidates,
  most likely run-off, movers, recent polls).
* `fr_compare()`: two or more candidates side by side: poll average today and
  its change, recent polls, election-day forecast, how often one finishes
  ahead of the other in the simulated first round, and their run-off.
* Charts ready to publish, as ggplot2 objects in the candidates' colours with a
  caption that credits the sources: `fr_plot_polls()`, `fr_plot_forecast()`,
  `fr_plot_history()`, `fr_plot_runoff()`, and `plot()` for comparisons and
  scenarios. With the demo data, charts and printouts say the data are
  fictional.
* `fr_export()` writes CSV files (optionally in the format a French Excel
  opens) with a note on the sources and the licence; `fr_cite()` gives the
  reference, the credit line and what the licence asks.
* Candidates can be named by identifier, name or short name, in any case, with
  or without accents, in every function.
* French guide ("Prise en main") next to the English one.
* ggplot2 is now a dependency.

## Earlier in this version

* First development version: `fr_update()`, the query functions and the
  `fr_scenario()` engine.
* `fr_demo()` gives synthetic demo data (fictional candidates) for trying the
  package, the examples, the vignette and the tests.
* "Getting started" vignette and pkgdown site.
* `fr_update()` with no source downloads the latest release of
  <https://github.com/malouche/fr2027-data>. If nothing can be downloaded
  (no release yet, or offline) it says so and leaves the cache unchanged.
