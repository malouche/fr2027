# Charts ready for an article

Each function returns a
[`ggplot2::ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html)
object in the candidates' own colours, with titles and axis labels in
the language set by
[`fr_language()`](https://malouche.github.io/fr2027/reference/fr_language.md)
and a caption that credits the sources and gives the date of the data,
as the licence requires. Print it to see it, save it with
[`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html),
or add layers and themes as with any ggplot.

## Usage

``` r
fr_plot_polls(
  candidates = NULL,
  since = NULL,
  until = NULL,
  points = TRUE,
  n = 8
)

fr_plot_forecast(target = c("share", "qualify", "win", "first"), n = 12)

fr_plot_history(
  target = c("win", "qualify", "first", "share"),
  candidates = NULL,
  since = NULL,
  until = NULL,
  n = 6
)

fr_plot_runoff(n = 8)
```

## Arguments

- candidates:

  Candidates to show (identifiers or names, see
  [`fr_polls()`](https://malouche.github.io/fr2027/reference/fr_polls.md)).
  `NULL` shows the leading candidates (`n` of them).

- since, until:

  Optional dates bounding the period shown.

- points:

  Show the individual polls as dots?

- n:

  Number of candidates (or pairings) shown when `candidates` is `NULL`.
  `fr_plot_polls()` also keeps the candidate who rose most in 30 days.

- target:

  For `fr_plot_forecast()`: `"share"` (first-round share), `"first"`,
  `"qualify"` (reach the run-off) or `"win"` (be elected). For
  `fr_plot_history()` the same choices.

## Value

A ggplot object.

## Details

- `fr_plot_polls()`: the poll average with its 90% interval, and the
  individual polls as dots.

- `fr_plot_forecast()`: the election-day forecast for every candidate:
  the projected first-round share with its interval, or the chance of
  finishing first, reaching the run-off or being elected.

- `fr_plot_history()`: how the forecast has moved over time.

- `fr_plot_runoff()`: the most likely run-off pairings and their
  favourite.

With the demo data the caption says the data are fictional.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo(), quiet = TRUE)     # fictional demo data
fr_plot_polls(c("cand_a", "cand_b", "cand_c"))

fr_plot_forecast("share")

fr_plot_forecast("win")

fr_plot_history("qualify")

fr_plot_runoff()

fr_language("fr"); fr_plot_forecast("qualify"); fr_language("en")

options(old)
```
