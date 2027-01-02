# Public attention: Wikipedia page views of the candidates

Daily views of each candidate's French and English Wikipedia article,
the candidate's share of the French views among the tracked candidates,
and a flag for unusual spikes. These are observed counts, not a poll and
not a forecast: attention is not voting intention, and a spike is often
a news event.

## Usage

``` r
fr_attention(candidate = NULL, since = NULL, until = NULL)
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

A data frame: `date`, `candidate_id`, `views_fr`, `views_en`, `share_fr`
(share of the French views among the tracked candidates, 0 to 1) and
`spike_fr` (`TRUE` on an unusual day).

## Details

Source: Wikimedia pageviews (CC0). Needs the `attention` table of the
data release; run
[`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)
if it is missing.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo(), quiet = TRUE)
head(fr_attention("cand_a"))
#>         date candidate_id views_fr views_en share_fr spike_fr
#> 1 2026-08-02       cand_a     7138     1428 0.310213    FALSE
#> 2 2026-08-03       cand_a     5341     1068 0.226400    FALSE
#> 3 2026-08-04       cand_a     5357     1071 0.244188    FALSE
#> 4 2026-08-05       cand_a     6684     1337 0.261820    FALSE
#> 5 2026-08-06       cand_a     4314      863 0.169031    FALSE
#> 6 2026-08-07       cand_a     5824     1165 0.208111    FALSE
options(old)
```
