# =============================================================================
# data-raw/make_demo.R: synthetic demo data for fr2027 (examples, vignette, tests)
#
# Builds every file of inst/extdata/demo (see fr_demo()) from scratch, with fictional
# candidates (cand_a ... cand_j), fictional pollsters and a made-up event
# calendar. Nothing here comes from real polls, markets or the FR2027 models;
# the files only have the same columns and the same internal coherence as the
# real export, so that the package can be tested in public.
#
# Coherence that the tests rely on:
#   - the polls rows of forecast_latest.csv (first, qualify, win) are computed
#     from simulation_sample.csv and runoff_scenarios.csv with the same rules as
#     fr_scenario(), so the scenario baseline reproduces them;
#   - each simulation sums to 100; some pairings are left out of the run-off
#     table on purpose, so that the "uncovered pairing" path is exercised.
#
# Run from the package root:  Rscript data-raw/make_demo.R
# =============================================================================

set.seed(20270418)
out <- file.path("inst", "extdata", "demo")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
unlink(list.files(out, pattern = "\\.(csv|json)$", full.names = TRUE))

as_of    <- as.Date("2026-11-30")
election <- as.Date("2027-04-18")
dates    <- seq(as.Date("2026-09-01"), as_of, by = "day")
n_sim    <- 1000L
SRC      <- "SYNTHETIC demo data (fr2027 data-raw/make_demo.R); not real polls"

# ---- candidates --------------------------------------------------------------
core <- paste0("cand_", letters[1:10])
ids  <- c(core, "other")
mu   <- c(26, 19, 17, 12, 7, 5, 4, 3, 2, 1, 4)          # election-day mean share, %
names(mu) <- ids
bloc <- c("right", "centre", "left", "centre", "right", "left", "left", "right", "left", "centre")
names(bloc) <- core
drift <- c(-2, 1.5, 1, -1, 0.5, 0, 0.3, 0, -0.2, -0.1, 0)    # share 1 Sep minus share 30 Nov
names(drift) <- ids
pal <- c("#0072B2", "#E69F00", "#D55E00", "#56B4E9", "#009E73",
         "#CC79A7", "#F0E442", "#999999", "#882255", "#44AA99")

cand_tab <- data.frame(
  candidate_id = c(core, "cand_k"),
  name = paste("Candidate", LETTERS[1:11]),
  party = paste("Party", LETTERS[1:11]),
  status = c(rep("declared", 10), "potential"),
  short_name = LETTERS[1:11],
  bloc = c(bloc, "centre"),
  colour = c(pal, "#777777"),
  line_dash = c(rep("solid", 10), "dash"),
  lineup = c(rep("core", 10), "extended"),
  contingent = c(rep(FALSE, 10), TRUE)
)

# ---- joint election-day sample ----------------------------------------------
# log-shares with a common bloc factor and an idiosyncratic term
draw <- function(means, n, s_bloc = 0.15, s_own = 0.22) {
  B <- unique(bloc)
  f <- matrix(stats::rnorm(n * length(B), 0, s_bloc), n, dimnames = list(NULL, B))
  Z <- matrix(stats::rnorm(n * length(ids), 0, s_own), n)
  Z <- sweep(Z, 2, log(means), "+")
  for (j in seq_along(core)) Z[, j] <- Z[, j] + f[, bloc[j]]
  S <- exp(Z); S <- 100 * S / rowSums(S)
  colnames(S) <- ids
  S
}
S <- draw(mu, n_sim)
S <- round(S, 3)

# ---- run-off table ----------------------------------------------------------
pair_id <- function(a, b) paste(pmin(a, b), pmax(a, b), sep = "_vs_")
p_win_tab <- data.frame(                                     # P(first-named wins)
  a = c("cand_a", "cand_a", "cand_a", "cand_a", "cand_b", "cand_b", "cand_c", "cand_a", "cand_b", "cand_c", "cand_d"),
  b = c("cand_b", "cand_c", "cand_d", "cand_e", "cand_c", "cand_d", "cand_d", "cand_f", "cand_e", "cand_e", "cand_e"),
  p = c(0.28, 0.58, 0.36, 0.45, 0.66, 0.57, 0.42, 0.52, 0.71, 0.55, 0.62),
  polled = c(TRUE, TRUE, TRUE, FALSE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE)
)
# store with candidate_a the alphabetically first id
swap <- p_win_tab$a > p_win_tab$b
p_win_tab[swap, c("a", "b")] <- p_win_tab[swap, c("b", "a")]
p_win_tab$p[swap] <- 1 - p_win_tab$p[swap]

top2 <- function(X) {
  C <- X[, core, drop = FALSE]
  f1 <- max.col(C, ties.method = "first")
  C2 <- C; C2[cbind(seq_len(nrow(C)), f1)] <- -Inf
  f2 <- max.col(C2, ties.method = "first")
  list(f1 = core[f1], f2 = core[f2])
}
pwin <- function(f1, f2) {
  key <- paste(f1, f2, sep = "|")
  tab <- c(stats::setNames(p_win_tab$p, paste(p_win_tab$a, p_win_tab$b, sep = "|")),
           stats::setNames(1 - p_win_tab$p, paste(p_win_tab$b, p_win_tab$a, sep = "|")))
  p <- unname(tab[key])
  list(p = ifelse(is.na(p), 0.5, p), covered = !is.na(p))
}
probs <- function(X) {
  t2 <- top2(X); pw <- pwin(t2$f1, t2$f2)
  data.frame(
    candidate_id = core,
    p_first = vapply(core, function(k) mean(t2$f1 == k), numeric(1)),
    p_qualify = vapply(core, function(k) mean(t2$f1 == k | t2$f2 == k), numeric(1)),
    p_win = vapply(core, function(k) mean((t2$f1 == k) * pw$p + (t2$f2 == k) * (1 - pw$p)), numeric(1)),
    p_win_via_unpolled = vapply(core, function(k) {
      w <- (t2$f1 == k) * pw$p + (t2$f2 == k) * (1 - pw$p)
      if (sum(w) == 0) NA_real_ else sum(w * !pw$covered) / sum(w)
    }, numeric(1)),
    row.names = NULL
  )
}
t2 <- top2(S)
p_pair <- table(pair_id(t2$f1, t2$f2)) / n_sim
ro_rows <- function(d, jitter) {
  pid <- pair_id(p_win_tab$a, p_win_tab$b)
  pp <- as.numeric(p_pair[pid]); pp[is.na(pp)] <- 0
  pa <- pmin(pmax(p_win_tab$p + jitter, 0.001), 0.999)
  data.frame(date = d, pairing_id = pid, candidate_a = p_win_tab$a, candidate_b = p_win_tab$b,
             p_pairing = round(pp, 4), p_a_wins = round(pa, 4), p_b_wins = round(1 - pa, 4),
             polled = p_win_tab$polled)
}
runoff_scen <- rbind(ro_rows(as_of - 7, stats::rnorm(nrow(p_win_tab), 0, 0.02)),
                     ro_rows(as_of, 0))

# ---- daily paths --------------------------------------------------------------
# share path: linear drift from (mu + drift) on 1 Sep to mu on 30 Nov, plus a
# small smooth wiggle; renormalised to 100 every day
frac <- as.numeric(as_of - dates) / as.numeric(as_of - dates[1])
wig <- sapply(ids, function(k) as.numeric(stats::filter(stats::rnorm(length(dates), 0, 0.25), rep(1 / 7, 7), circular = TRUE)))
path <- sapply(ids, function(k) mu[k] + drift[k] * frac) + wig
path <- pmax(path, 0.3); path <- 100 * path / rowSums(path)
path[nrow(path), ] <- mu
rownames(path) <- as.character(dates)

# forecast history: rescale the sample to each day's means and recompute
evol <- do.call(rbind, lapply(seq_along(dates), function(i) {
  X <- sweep(S, 2, path[i, ] / colMeans(S), "*"); X <- 100 * X / rowSums(X)
  p <- probs(X)
  q <- apply(X[, core], 2, stats::quantile, probs = c(0.05, 0.5, 0.95), names = FALSE)
  data.frame(date = dates[i], candidate_id = core, lineup = "core",
             days_to_first_round = as.integer(election - dates[i]),
             share_mean = round(colMeans(X[, core]), 2), share_q05 = round(q[1, ], 2),
             share_q50 = round(q[2, ], 2), share_q95 = round(q[3, ], 2),
             p_first = signif(p$p_first, 4), p_qualify = signif(p$p_qualify, 4),
             p_win = signif(p$p_win, 4), p_win_via_unpolled = signif(p$p_win_via_unpolled, 4),
             row.names = NULL)
}))

# poll average: the path without election-day uncertainty
avg <- do.call(rbind, lapply(core, function(k) {
  sd <- 0.25 + 0.04 * path[, k]
  data.frame(date = dates, candidate_id = k, mean = round(path[, k], 2), sd = round(sd, 3),
             q05 = round(path[, k] - 1.645 * sd, 2), q95 = round(path[, k] + 1.645 * sd, 2),
             fitted_on = as_of, row.names = NULL)
}))

# ---- polls ------------------------------------------------------------------
pollsters <- c("Institut Alpha", "Beta Opinion", "Gamma Research", "Delta Panel", "Epsilon Survey")
house <- c(0.6, -0.4, 0, 0.3, -0.5)                          # house effect on cand_a, points
wave_days <- sort(unique(c(seq(dates[2], as_of - 1, by = 3))))
polls <- do.call(rbind, lapply(seq_along(wave_days), function(i) {
  d <- wave_days[i]; ps <- (i - 1) %% length(pollsters) + 1
  n <- sample(900:2000, 1)
  m <- path[as.character(d), core]
  m["cand_a"] <- m["cand_a"] + house[ps]
  sh <- pmax(round(m + stats::rnorm(length(core), 0, 100 * sqrt(m / 100 * (1 - m / 100) / n) * 1.3)), 0.5)
  data.frame(fieldwork_end = d, fieldwork_start = d - sample(1:3, 1), pollster = pollsters[ps],
             commissioner = "", sample_size = n,
             wave_id = paste(gsub(" ", "", pollsters[ps]), d, sep = "_"),
             hypothesis_id = sprintf("h%04d", i), candidate_id = core, share = sh,
             source = SRC, row.names = NULL)
}))

# ---- run-off shares (polled pairings) ---------------------------------------
pol <- p_win_tab[p_win_tab$polled, ]
ro_share <- do.call(rbind, lapply(seq_len(nrow(pol)), function(j) {
  final <- 50 + 2.5 * stats::qnorm(pol$p[j])
  s <- final + 0.8 * frac * sign(stats::rnorm(1)) + as.numeric(stats::filter(stats::rnorm(length(dates), 0, 0.2), rep(1 / 7, 7), circular = TRUE))
  data.frame(date = dates, pairing_id = pair_id(pol$a[j], pol$b[j]), candidate_a = pol$a[j],
             candidate_b = pol$b[j], share_a = round(s, 2), share_a_q05 = round(s - 1.5, 2),
             share_a_q95 = round(s + 1.5, 2), fitted_on = as_of, row.names = NULL)
}))

# ---- latest forecast ----------------------------------------------------------
pb <- probs(S)
qs <- apply(S[, core], 2, stats::quantile, probs = c(0.05, 0.25, 0.5, 0.75, 0.95), names = FALSE)
fl_row <- function(k, target, source, value, sd = NA, q = rep(NA, 5), w = c(NA, NA)) {
  data.frame(forecast_date = as_of, made_on = paste0(as_of, "T05:00:00Z"),
             horizon_days = as.integer(election - as_of), candidate_id = k, target = target,
             source = source, lineup = "core", value = value, sd = sd,
             q05 = q[1], q25 = q[2], q50 = q[3], q75 = q[4], q95 = q[5], identified = NA,
             as_of = as_of, lag_days = 0L, w_polls = w[1], w_markets = w[2], sha256 = "synthetic")
}
fl <- list()
for (i in seq_along(core)) {
  k <- core[i]
  fl[[length(fl) + 1]] <- fl_row(k, "share", "polls", round(mean(S[, k]), 2), round(stats::sd(S[, k]), 4), round(qs[, i], 2))
  for (tg in c("first", "qualify", "win")) {
    v <- pb[i, paste0("p_", tg)]
    fl[[length(fl) + 1]] <- fl_row(k, tg, "polls", signif(v, 4), signif(sqrt(v * (1 - v) / n_sim), 3))
  }
}
# markets and pool: perturbed, renormalised probabilities (first and win only)
mk <- function(p, total) { x <- pmax(p * exp(stats::rnorm(length(p), 0, 0.25)), 1e-4); total * x / sum(x) }
for (tg in c("first", "win")) {
  pm <- mk(pb[[paste0("p_", tg)]], 1)
  pool <- 0.6 * pb[[paste0("p_", tg)]] + 0.4 * pm
  for (i in seq_along(core)) {
    fl[[length(fl) + 1]] <- fl_row(core[i], tg, "markets", signif(pm[i], 4))
    fl[[length(fl) + 1]] <- fl_row(core[i], tg, "pool", signif(pool[i], 4), w = c(0.6, 0.4))
  }
}
fl <- do.call(rbind, fl)

# ---- events -------------------------------------------------------------------
events <- data.frame(
  event_date = as.Date(c("2026-03-02", "2026-05-14", "2026-06-20", "2026-09-10",
                         "2026-10-01", "2026-10-22", "2026-11-12", "2026-11-26")),
  event_type = c("candidacy_announcement", "candidacy_announcement", "party_nomination",
                 "candidacy_announcement", "debate", "court_ruling", "party_nomination", "debate"),
  candidate_ids = c("cand_b", "cand_a", "cand_c", "cand_d", "cand_a;cand_b;cand_c",
                    "cand_e", "cand_f", "cand_b;cand_d"),
  description = paste("Fictional event for testing:",
                      c("Candidate B declares.", "Candidate A declares.", "Party C nominates Candidate C.",
                        "Candidate D declares.", "First televised debate.", "A court rules in a case involving Candidate E.",
                        "Party F nominates Candidate F.", "Debate between Candidates B and D.")),
  source_url = "",
  verified = TRUE
)

# ---- phase 2 tables: pollsters, dynamics, changes, attention ------------------
# All of this is made up: same columns as the real export, invented values.
hs <- c(0.6, -0.4, 0, 0.3, -0.5)
pollster_house <- do.call(rbind, lapply(seq_along(pollsters), function(p) {
  h <- c(cand_a = house[p], stats::setNames(round(stats::rnorm(length(core) - 1, 0, 0.25), 2), core[-1]))
  se <- 0.15 + 0.005 * mu[core]
  data.frame(pollster = pollsters[p], candidate_id = core, house = round(h, 2),
             house_q05 = round(h - 1.645 * se, 2), house_q95 = round(h + 1.645 * se, 2),
             clear = (h - 1.645 * se > 0) | (h + 1.645 * se < 0), row.names = NULL)
}))
ord <- core[order(-mu[core])]
pollster_agreement <- data.frame(
  place = 1:5, candidate_id = ord[1:5], n_pollsters = c(5, 5, 5, 4, 4),
  share_pollsters = c(1, 1, 1, 0.8, 0.8), kendall_w = c(0.95, 0.95, 0.91, 0.91, 0.84),
  n_pollsters_total = 5)
pollster_dispersion <- do.call(rbind, lapply(c(2017, 2022), function(cy)
  data.frame(cycle = cy, candidate_id = core, n_polls = sample(60:180, length(core), TRUE),
             n_pollsters = sample(6:10, length(core), TRUE),
             rms_gap = round(0.1 + 0.05 * mu[core] * stats::runif(length(core), 0.6, 1.2), 2),
             rms_expected = round(0.15 + 0.03 * mu[core], 2), row.names = NULL)))
pollster_dispersion$ratio_raw <- round(pollster_dispersion$rms_gap / pollster_dispersion$rms_expected, 2)
pollster_dispersion$ratio_net <- round(pollster_dispersion$ratio_raw * 0.65, 2)
last_wave <- do.call(rbind, lapply(pollsters, function(p) {
  x <- polls[polls$pollster == p, ]; x[x$fieldwork_end == max(x$fieldwork_end), ]
}))
pollster_latest <- data.frame(pollster = last_wave$pollster, wave_id = last_wave$wave_id,
                              date = last_wave$fieldwork_end, sample_size = last_wave$sample_size,
                              candidate_id = last_wave$candidate_id, share = last_wave$share)

slope <- (path[nrow(path), core] - path[nrow(path) - 14, core]) / 2          # points per week
lvl <- path[nrow(path), core]
sp_se <- 0.35 + 0.02 * lvl
dynamics_speed <- data.frame(
  candidate_id = core, window_days = 14L, through = as_of - 5, n_polls = 20L + sample(0:30, 10),
  level = round(lvl, 2), speed = round(slope, 3), speed_lo = round(slope - 1.645 * sp_se, 3),
  speed_hi = round(slope + 1.645 * sp_se, 3), p_rising = round(stats::pnorm(slope / sp_se), 4),
  accel = round(stats::rnorm(10, 0, 0.3), 3), row.names = NULL)
dynamics_speed$accel_lo <- round(dynamics_speed$accel - 0.75, 3)
dynamics_speed$accel_hi <- round(dynamics_speed$accel + 0.75, 3)
dynamics_speed$m1_speed <- round(stats::rnorm(10, 0, 0.05), 3)
dynamics_chances <- do.call(rbind, lapply(c("qualify", "win"), function(q) {
  p <- pb[[paste0("p_", q)]]; sp <- round(stats::rnorm(10, 0, 0.15), 3)
  data.frame(candidate_id = core, quantity = q, window_days = 14L, date = as_of - 8,
             p_now = signif(p, 4), speed = sp, ratio = round(sp / 0.15, 2),
             pace = ifelse(abs(sp) > 0.25, "unusually fast", ifelse(abs(sp) > 0.12, "fast", "usual")),
             row.names = NULL)
}))
sw <- function(a, b) {
  gap <- unname(lvl[a] - lvl[b]); cl <- unname(slope[b] - slope[a]) / 2
  data.frame(ahead = a, behind = b, with_error = TRUE, date = as_of, days_left = as.integer(election - as_of),
             gap_now = round(gap, 2), p_behind_ahead = round(stats::pnorm(-gap / (2 + 2 * sqrt(0.15))), 4),
             closing = round(cl, 3), closing_sd = 0.25,
             weeks_to_catch = if (cl > 0) round(gap / cl, 1) else NA_real_,
             weeks_to_catch_fast = round(gap / (abs(cl) + 0.4), 1))
}
dynamics_switch <- rbind(sw("cand_a", "cand_b"), sw("cand_b", "cand_c"), sw("cand_c", "cand_d"), sw("cand_d", "cand_e"))
mk_ch <- function(w) {
  from <- as_of - w
  v0 <- path[as.character(from), core]; v1 <- path[as.character(as_of), core]
  sd <- 0.1 + 0.025 * v1; d <- v1 - v0
  data.frame(window_days = w, candidate_id = core, date_from = from, date_to = as_of,
             value_from = round(v0, 2), value_to = round(v1, 2), delta = round(d, 2), sd_delta = round(sd, 3),
             lo = round(d - 1.645 * sd, 3), hi = round(d + 1.645 * sd, 3),
             clear = abs(d) > 1.645 * sd, direction = ifelse(abs(d) > 1.645 * sd, ifelse(d > 0, "up", "down"), "none"),
             metric = "poll_average", unit = "points", row.names = NULL)
}
changes <- do.call(rbind, lapply(c(7L, 14L, 30L), mk_ch))
adates <- seq(as_of - 120, as_of, by = "day")
attention <- do.call(rbind, lapply(core, function(k) {
  base <- 400 * mu[k]^0.8
  v <- round(base * exp(stats::rnorm(length(adates), 0, 0.25)))
  v[length(v) - 10] <- v[length(v) - 10] * 4                                 # one spike
  data.frame(date = adates, candidate_id = k, views_fr = v, views_en = round(v * 0.2),
             row.names = NULL)
}))
attention$share_fr <- round(attention$views_fr / stats::ave(attention$views_fr, attention$date, FUN = sum), 6)
med <- stats::ave(attention$views_fr, attention$candidate_id, FUN = stats::median)
attention$spike_fr <- attention$views_fr > 2.5 * med

# ---- metadata -------------------------------------------------------------------
meta <- list(
  build_time_utc = paste0(as_of, "T18:00:00Z"),
  synthetic = TRUE,
  note = "Synthetic test fixture. Fictional candidates, pollsters and events.",
  sources = list(
    list(id = "polls", name = "Synthetic polls", licence = "MIT (fictional data)",
         url = "", last_observation = as.character(max(polls$fieldwork_end)),
         published = "fictional poll-level shares"),
    list(id = "markets", name = "Synthetic market-model estimates", licence = "MIT (fictional data)",
         url = "", last_observation = as.character(as_of), published = "fictional model estimates")
  ),
  rows = list(polls = nrow(polls), forecast = nrow(fl))
)
sample_meta <- list(as_of = as.character(as_of), n_sim = n_sim, seed = 20270418L, lineup = "core",
                    members = core, h = as.integer(election - as_of),
                    note = "SYNTHETIC joint first-round shares (%); 'other' bundles the minor candidates")

# ---- write ----------------------------------------------------------------------
wcsv <- function(x, f) utils::write.csv(x, file.path(out, f), row.names = FALSE, na = "")
smp_long <- data.frame(sim = rep(seq_len(n_sim), each = length(ids)),
                       candidate_id = rep(ids, times = n_sim),
                       share = as.vector(t(S)))
wcsv(cand_tab, "candidates.csv")
wcsv(polls, "polls_observed.csv")
wcsv(avg, "polls_average.csv")
wcsv(fl, "forecast_latest.csv")
wcsv(evol, "forecast_evolution.csv")
wcsv(runoff_scen, "runoff_scenarios.csv")
wcsv(ro_share, "runoff_share.csv")
wcsv(events, "events.csv")
wcsv(smp_long, "simulation_sample.csv")
for (nm in c("pollster_house", "pollster_agreement", "pollster_dispersion", "pollster_latest",
             "dynamics_speed", "dynamics_chances", "dynamics_switch", "changes", "attention"))
  wcsv(get(nm), paste0(nm, ".csv"))
writeLines(jsonlite::toJSON(meta, auto_unbox = TRUE, pretty = TRUE, null = "null"), file.path(out, "metadata.json"))
writeLines(jsonlite::toJSON(sample_meta, auto_unbox = TRUE, pretty = TRUE), file.path(out, "sample_meta.json"))

cat("demo data written to", out, "\n")
print(pb[order(-pb$p_win), c("candidate_id", "p_first", "p_qualify", "p_win")], row.names = FALSE)
print(round(utils::head(sort(p_pair, decreasing = TRUE), 8), 3))
