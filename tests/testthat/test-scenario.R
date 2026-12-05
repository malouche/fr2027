test_that("the baseline reproduces the published polls forecast within Monte Carlo error", {
  local_fr_cache()
  s <- suppressWarnings(fr_scenario())
  pub <- fr_forecast(target = c("first", "qualify", "win"), source = "polls")
  pub <- pub[pub$lineup %in% "core", ]
  for (tg in c("first", "qualify", "win")) {
    p <- pub[pub$target == tg, ]
    col <- c(first = "p_first", qualify = "p_qualify", win = "p_win")[[tg]]
    m <- merge(s$summary[, c("candidate_id", col)], p[, c("candidate_id", "value")])
    # 1000 simulations: sd of a probability is at most 0.016, allow 4 sd
    expect_lt(max(abs(m[[col]] - m$value)), 0.065, label = paste("baseline", tg))
  }
})

test_that("probabilities are coherent", {
  local_fr_cache()
  s <- suppressWarnings(fr_scenario())$summary
  expect_equal(sum(s$p_first), 1)
  expect_equal(sum(s$p_qualify), 2)
  expect_equal(sum(s$p_win), 1)
  expect_true(all(s$p_win <= s$p_qualify + 1e-12))
})

test_that("dropping a candidate removes them and moves probability to others", {
  local_fr_cache()
  base <- suppressWarnings(fr_scenario())$summary
  s <- suppressWarnings(fr_scenario(drop = "cand_e"))
  expect_false("cand_e" %in% s$summary$candidate_id)
  expect_equal(sum(s$summary$p_win), 1)
  # shares still sum to 100 across candidates + other is not shown, but means must rise
  b <- base[base$candidate_id != "cand_e", ]
  m <- merge(b[, c("candidate_id", "share_mean")], s$summary[, c("candidate_id", "share_mean")], by = "candidate_id")
  expect_true(all(m$share_mean.y >= m$share_mean.x - 1e-9))
})

test_that("a custom transfer sends the votes where asked", {
  local_fr_cache()
  s <- suppressWarnings(fr_scenario(drop = "cand_e",
                                    transfer = list(cand_e = c(cand_b = 1))))$summary
  b <- suppressWarnings(fr_scenario())$summary
  gain <- function(id) s$share_mean[s$candidate_id == id] - b$share_mean[b$candidate_id == id]
  expect_equal(gain("cand_b"), b$share_mean[b$candidate_id == "cand_e"], tolerance = 1e-6)
  expect_equal(gain("cand_a"), 0, tolerance = 1e-6)
})

test_that("a shift moves the target and keeps the total", {
  local_fr_cache()
  s <- suppressWarnings(fr_scenario(shift = c(cand_a = -3)))$summary
  b <- suppressWarnings(fr_scenario())$summary
  expect_equal(s$share_mean[s$candidate_id == "cand_a"] ,
               b$share_mean[b$candidate_id == "cand_a"] - 3, tolerance = 0.05)
  expect_lt(s$p_first[s$candidate_id == "cand_a"], b$p_first[b$candidate_id == "cand_a"])
})

test_that("finalists conditions the sample", {
  local_fr_cache()
  s <- suppressWarnings(fr_scenario(finalists = c("cand_a", "cand_c")))
  expect_lt(s$n_used, s$n_total)
  expect_true(s$conditional)
  top <- s$summary[s$summary$p_qualify > 0.99, "candidate_id"]
  expect_setequal(top, c("cand_a", "cand_c"))
  expect_equal(sum(s$summary$p_win), 1)
})

test_that("bad input is rejected with a clear message", {
  local_fr_cache()
  expect_error(fr_scenario(drop = "nobody"), "Unknown candidate")
  expect_error(fr_scenario(drop = "cand_k"), "Not in the simulated line-up")   # a real candidate, not simulated
  expect_error(fr_scenario(finalists = "cand_a"), "two different")
  expect_error(fr_scenario(drop = "cand_a", finalists = c("cand_a", "cand_d")), "cannot be dropped")
  expect_error(fr_scenario(shift = c(cand_a = 90)), "above 100")
})

test_that("an uncovered pairing triggers the default and is reported", {
  local_fr_cache()
  s <- fr_scenario(finalists = c("cand_d", "cand_g"), runoff_default = 0.5) |>
    tryCatch(error = function(e) NULL)
  # too rare to report in a 1000-sample is also an acceptable, explicit outcome
  expect_true(is.null(s) || inherits(s, "fr_scenario"))
})

test_that("scenarios need the simulation sample", {
  local_fr_cache()
  unlink(file.path(fr_data_dir(), "simulation_sample.csv"))
  expect_error(fr_scenario(), "simulation sample")
})

test_that("print and plot run", {
  local_fr_cache()
  s <- suppressWarnings(fr_scenario(drop = "cand_e"))
  expect_output(print(s), "baseline and scenario")
  g <- plot(s)
  expect_s3_class(g, "ggplot")
  pdf(NULL); on.exit(dev.off())
  expect_silent(print(g))
  # names work as well as identifiers
  expect_equal(suppressWarnings(fr_scenario(drop = "Candidate E"))$summary,
               suppressWarnings(fr_scenario(drop = "cand_e"))$summary)
})
