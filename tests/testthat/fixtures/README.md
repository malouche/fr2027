# Test fixtures

Synthetic data, built by `data-raw/make_fixtures.R`. The candidates
(`cand_a` to `cand_k`), pollsters and events are fictional; nothing comes from
real polls, prediction markets or the FR2027 models. The files have the same
columns as the real export and the same internal coherence: the polls rows of
`forecast_latest.csv` are computed from `simulation_sample.csv` and
`runoff_scenarios.csv` with the rules of `fr_scenario()`.

To rebuild them, run `Rscript data-raw/make_fixtures.R` from the package root.
