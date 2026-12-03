# What is in the local cache

What is in the local cache

## Usage

``` r
fr_info()
```

## Value

A list with `source`, `retrieved_at`, `as_of`, `age_days` (days between
`as_of` and today) and `scenarios` (is the simulation sample
available?), printed in a readable form. `NULL` if the cache is empty.
