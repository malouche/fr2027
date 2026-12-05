# Scenario analysis on the simulated first round

Starts from a joint sample of simulated election-day first-round results
(one row per simulation, one column per candidate plus "other"), applies
your hypotheses, and recomputes who finishes first, who qualifies and
who is elected. Run-off outcomes use the model's probability that each
side wins each pairing
([`fr_runoff()`](https://malouche.github.io/fr2027/reference/fr_runoff.md)).

## Usage

``` r
fr_scenario(
  drop = NULL,
  transfer = NULL,
  shift = NULL,
  finalists = NULL,
  runoff_default = 0.5
)
```

## Arguments

- drop:

  Candidates who do not run (identifiers or names, as in
  [`fr_polls()`](https://malouche.github.io/fr2027/reference/fr_polls.md)).
  Their share is redistributed to the remaining candidates.

- transfer:

  Optional named list giving, for a dropped candidate, the named weights
  of where their votes go, for example
  `list(retailleau_bruno = c(philippe_edouard = 0.6, lepen_marine = 0.3, other = 0.1))`.
  Weights are normalised to sum to one. Without it, votes are
  redistributed in proportion to each remaining candidate's simulated
  share.

- shift:

  Named numeric vector of percentage-point changes in first-round
  support, for example `c(lepen_marine = -2)`. All other columns are
  rescaled proportionally to keep the total at 100.

- finalists:

  Two candidate identifiers: condition on exactly this pairing reaching
  the run-off.

- runoff_default:

  Probability that the first-named candidate wins a pairing the fit does
  not cover.

## Value

An object of class `fr_scenario`: a list with `summary` (per candidate:
mean share and 90% interval, `p_first`, `p_qualify`, `p_win`, and the
same probabilities in the baseline with their change), `pairings`
(probability of each finalist pairing), `n_used` and `n_total`
(simulations kept and available), `as_of` and `call`.

## Details

Hypotheses are applied in this order: `drop`, then `shift`, then
`finalists`.

## What this is and is not

A scenario is an arithmetic re-allocation of simulated vote shares, not
a new model fit. In particular:

- run-off win probabilities are those of the fitted model and do **not**
  change when you drop a candidate (their voters are redistributed in
  the first round only);

- pairings that the fit has not covered fall back to `runoff_default`
  and trigger a warning that reports how much probability mass they
  carry;

- with `finalists`, results are conditional on that pairing and the
  remaining uncertainty is only the run-off.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo(), quiet = TRUE)     # fictional demo data
s <- fr_scenario(drop = "cand_c")
s
#> !! DEMO DATA: fictional candidates and polls, not real results.
#> Chance of being elected: baseline and scenario
#>   fr_scenario(drop = "cand_c")
#>   Data as of 30 November 2026; 1000/1000 simulations
#> 
#>   candidate  first round  run-off  elected - baseline  elected - scenario  change
#>   B          23.0%        93%      43%                 67%                 +24   
#>   A          31.1%        98%      37%                 28%                 -9    
#>   D          14.7%        9%       2%                  5%                  +3    
#> 
#> A scenario re-allocates simulated first-round votes; it is not a new model fit.
plot(s)

fr_scenario(finalists = c("cand_a", "cand_c"))
#> !! DEMO DATA: fictional candidates and polls, not real results.
#> Chance of being elected: baseline and scenario
#>   fr_scenario(finalists = c("cand_a", "cand_c"))
#>   Data as of 30 November 2026; 369/1000 simulations (conditional on the chosen pairing)
#> 
#>   candidate  first round  run-off  elected - baseline  elected - scenario  change
#>   A          26.4%        100%     37%                 58%                 +21   
#>   C          20.3%        100%     18%                 42%                 +24   
#>   B          15.5%        0%       43%                 0%                  -43   
#>   D          11.0%        0%       2%                  0%                  -2    
#> 
#> A scenario re-allocates simulated first-round votes; it is not a new model fit.
options(old)
```
