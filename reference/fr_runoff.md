# Run-off pairings

Probability that each pairing reaches the run-off and the probability
that each side wins it, on the latest date.

## Usage

``` r
fr_runoff(polled = FALSE)
```

## Arguments

- polled:

  If `TRUE`, keep only pairings that have been polled; the others rest
  on the model's hierarchical prior and are much less certain.

## Value

A data frame: `pairing_id`, `candidate_a`, `candidate_b`, `p_pairing`,
`p_a_wins`, `p_b_wins`, `polled`.
