# Compare candidates

Puts two or more candidates side by side, the way you would for an
article or a debate: where they stand in the poll average today and how
that moved, what the latest polls say, the forecast for election day,
how often one finishes ahead of the other in the simulated first round,
and what happens if they meet in the run-off.

## Usage

``` r
fr_compare(candidates, days = 30)
```

## Arguments

- candidates:

  Two or more candidates: identifiers, names or short names (see
  [`fr_polls()`](https://malouche.github.io/fr2027/reference/fr_polls.md)).

- days:

  Window, in days, for the change in the poll average and for the recent
  polls.

## Value

An object of class `fr_compare`, printed as a readable comparison in the
language set by
[`fr_language()`](https://malouche.github.io/fr2027/reference/fr_language.md).
It is a list of data frames you can use directly:

- `today`: latest poll average (`mean`, `q05`, `q95`) and its change
  over `days` (`change`, points);

- `polls`: polls in the window: number, mean, minimum, maximum, and the
  latest poll (date, pollster, share);

- `forecast`: election-day forecast (`extended` marks a candidate
  outside the reference line-up; share and 90% interval, chances of
  finishing first, reaching the run-off and being elected);

- `head_to_head`: one row per pair: `p_a_ahead` (share of simulations in
  which `a` finishes ahead of `b`), the election-day gap in points
  (`gap`, `gap_q05`, `gap_q95`) and the gap today (`gap_today`);

- `runoff`: one row per pair: chance of that run-off, chance that `a`
  wins it, the polled run-off share of `a` and whether the pairing was
  polled.

[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
candidates' poll averages and polls.

## Details

"Finishing ahead" comes from the joint sample of simulated election-day
results
([`fr_scenario()`](https://malouche.github.io/fr2027/reference/fr_scenario.md)
uses the same sample), so it accounts for the fact that rivals' scores
move together. The gap today is the difference of the two poll averages.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo(), quiet = TRUE)     # fictional demo data
x <- fr_compare(c("cand_a", "cand_c"))
x
#> !! DEMO DATA: fictional candidates and polls, not real results.
#> Comparing A and C
#> 
#> Today: poll average on 30 November 2026 (90% interval), change over 30 days
#> ---------------------------------------------------------------------------
#>   candidate  poll average  90% interval  change
#>   A          26.0%         23.9 to 28.1  +0.8  
#>   C          17.0%         15.5 to 18.5  -0.5  
#> 
#> Polls of the last 30 days
#> -------------------------
#>   candidate  polls  poll average  min-max  latest poll                           
#>   A          10     24.8%         22-27    24% (Epsilon Survey, 28 November 2026)
#>   C          10     16.7%         14-20    17% (Epsilon Survey, 28 November 2026)
#> 
#> Election day (18 April 2027), according to the polls
#> ----------------------------------------------------
#>   candidate  first round  90% interval  first  run-off  elected
#>   A          25.6%        17.7 to 34.9  70%    92%      37%    
#>   C          17.2%        11.2 to 24.3  11%    43%      18%    
#> 
#> Who finishes ahead in the first round?
#> --------------------------------------
#>   A ahead of C: 85% of simulations; gap +8.5 points (90%: -4.1 to 21.5). Gap today: +9.0.
#> 
#> If they meet in the run-off
#> ---------------------------
#>   A vs C: chance of this run-off 37%; A wins with probability 58% (polls: 50.4%, 90%: 48.9 to 51.9).
#> 
#> Model estimates, not certainties. Chart: plot(x). Tables: x$today, x$polls, x$forecast, x$head_to_head, x$runoff.
x$head_to_head
#>        a      b p_a_ahead      gap   gap_q05  gap_q95 gap_today
#> 1 cand_a cand_c     0.848 8.454564 -4.080661 21.49296         9
plot(x)

fr_compare(c("A", "B", "C"))           # short names work too
#> !! DEMO DATA: fictional candidates and polls, not real results.
#> Comparing A, B and C
#> 
#> Today: poll average on 30 November 2026 (90% interval), change over 30 days
#> ---------------------------------------------------------------------------
#>   candidate  poll average  90% interval  change
#>   A          26.0%         23.9 to 28.1  +0.8  
#>   B          19.0%         17.3 to 20.7  -0.4  
#>   C          17.0%         15.5 to 18.5  -0.5  
#> 
#> Polls of the last 30 days
#> -------------------------
#>   candidate  polls  poll average  min-max  latest poll                           
#>   A          10     24.8%         22-27    24% (Epsilon Survey, 28 November 2026)
#>   B          10     19.2%         17-21    19% (Epsilon Survey, 28 November 2026)
#>   C          10     16.7%         14-20    17% (Epsilon Survey, 28 November 2026)
#> 
#> Election day (18 April 2027), according to the polls
#> ----------------------------------------------------
#>   candidate  first round  90% interval  first  run-off  elected
#>   A          25.6%        17.7 to 34.9  70%    92%      37%    
#>   B          18.9%        12.9 to 26.0  18%    60%      43%    
#>   C          17.2%        11.2 to 24.3  11%    43%      18%    
#> 
#> Who finishes ahead in the first round?
#> --------------------------------------
#>   A ahead of B: 80% of simulations; gap +6.7 points (90%: -6.6 to 20.4). Gap today: +7.0.
#>   A ahead of C: 85% of simulations; gap +8.5 points (90%: -4.1 to 21.5). Gap today: +9.0.
#>   B ahead of C: 60% of simulations; gap +1.7 points (90%: -9.4 to 12.5). Gap today: +2.0.
#> 
#> If they meet in the run-off
#> ---------------------------
#>   A vs B: chance of this run-off 52%; B wins with probability 72% (polls: 51.5%, 90%: 50.0 to 53.0).
#>   A vs C: chance of this run-off 37%; A wins with probability 58% (polls: 50.4%, 90%: 48.9 to 51.9).
#>   B vs C: chance of this run-off 6%; B wins with probability 66% (polls: 51.0%, 90%: 49.5 to 52.5).
#> 
#> Model estimates, not certainties. Chart: plot(x). Tables: x$today, x$polls, x$forecast, x$head_to_head, x$runoff.
options(old)
```
