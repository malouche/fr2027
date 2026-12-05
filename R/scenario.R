#' Scenario analysis on the simulated first round
#'
#' Starts from a joint sample of simulated election-day first-round results
#' (one row per simulation, one column per candidate plus "other"), applies your
#' hypotheses, and recomputes who finishes first, who qualifies and who is
#' elected. Run-off outcomes use the model's probability that each side wins
#' each pairing ([fr_runoff()]).
#'
#' Hypotheses are applied in this order: `drop`, then `shift`, then `finalists`.
#'
#' @section What this is and is not:
#' A scenario is an arithmetic re-allocation of simulated vote shares, not a
#' new model fit. In particular:
#' * run-off win probabilities are those of the fitted model and do **not**
#'   change when you drop a candidate (their voters are redistributed in the
#'   first round only);
#' * pairings that the fit has not covered fall back to `runoff_default` and
#'   trigger a warning that reports how much probability mass they carry;
#' * with `finalists`, results are conditional on that pairing and the
#'   remaining uncertainty is only the run-off.
#'
#' @param drop Candidates who do not run (identifiers or names, as in [fr_polls()]). Their share is
#'   redistributed to the remaining candidates.
#' @param transfer Optional named list giving, for a dropped candidate, the
#'   named weights of where their votes go, for example
#'   `list(retailleau_bruno = c(philippe_edouard = 0.6, lepen_marine = 0.3, other = 0.1))`.
#'   Weights are normalised to sum to one. Without it, votes are redistributed
#'   in proportion to each remaining candidate's simulated share.
#' @param shift Named numeric vector of percentage-point changes in first-round
#'   support, for example `c(lepen_marine = -2)`. All other columns are
#'   rescaled proportionally to keep the total at 100.
#' @param finalists Two candidate identifiers: condition on exactly this pairing
#'   reaching the run-off.
#' @param runoff_default Probability that the first-named candidate wins a
#'   pairing the fit does not cover.
#' @return An object of class `fr_scenario`: a list with `summary` (per
#'   candidate: mean share and 90% interval, `p_first`, `p_qualify`, `p_win`, and
#'   the same probabilities in the baseline with their change), `pairings`
#'   (probability of each finalist pairing), `n_used` and `n_total` (simulations
#'   kept and available), `as_of` and `call`.
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo(), quiet = TRUE)     # fictional demo data
#' s <- fr_scenario(drop = "cand_c")
#' s
#' plot(s)
#' fr_scenario(finalists = c("cand_a", "cand_c"))
#' options(old)
#' @export
fr_scenario <- function(drop = NULL, transfer = NULL, shift = NULL, finalists = NULL,
                        runoff_default = 0.5) {
  smp <- .fr_sample()
  ro <- fr_runoff()
  # accept names as well as identifiers
  cd <- fr_candidates()
  ids <- function(v) if (is.null(v)) NULL else .fr_ids(v, cd)
  drop <- ids(drop)
  finalists <- ids(finalists)
  if (!is.null(shift)) names(shift) <- ids(names(shift))
  if (!is.null(transfer)) {
    names(transfer) <- ids(names(transfer))
    transfer <- lapply(transfer, function(w) {
      nm <- names(w); real <- nm != "other"
      nm[real] <- ids(nm[real]); stats::setNames(w, nm)
    })
  }
  cands <- colnames(smp$S)[colnames(smp$S) != "other"]
  chk <- function(ids, what) {
    bad <- setdiff(ids, cands)
    if (length(bad)) stop("Not in the simulated line-up (", what, "): ", paste(bad, collapse = ", "),
                          ". Available: ", paste(cands, collapse = ", "), call. = FALSE)
  }
  chk(drop, "drop"); chk(names(shift), "shift"); chk(finalists, "finalists")
  if (!is.null(finalists) && (length(finalists) != 2 || anyDuplicated(finalists))) {
    stop("`finalists` must be two different candidates.", call. = FALSE)
  }
  if (length(drop) >= length(cands) - 1) stop("Too many candidates dropped.", call. = FALSE)
  if (!is.null(finalists) && any(finalists %in% drop)) stop("A finalist cannot be dropped.", call. = FALSE)

  base <- .fr_summarise(smp$S, ro, runoff_default)
  X <- smp$S
  for (d in drop) X <- .fr_drop(X, d, transfer[[d]])
  if (!is.null(shift)) X <- .fr_shift(X, shift)

  keep <- rep(TRUE, nrow(X))
  if (!is.null(finalists)) {
    top <- .fr_top2(X)
    cn <- colnames(X)
    f1 <- cn[top$first]; f2 <- cn[top$second]
    keep <- (f1 == finalists[1] & f2 == finalists[2]) | (f1 == finalists[2] & f2 == finalists[1])
    if (sum(keep) < 30) {
      stop("Only ", sum(keep), " of ", nrow(X), " simulations end in that pairing; ",
           "too few to report. Try a more likely pairing or a larger sample.", call. = FALSE)
    }
  }
  scen <- .fr_summarise(X[keep, , drop = FALSE], ro, runoff_default)
  sm <- scen$summary
  b <- base$summary
  sm$p_first_base <- b$p_first[match(sm$candidate_id, b$candidate_id)]
  sm$p_qualify_base <- b$p_qualify[match(sm$candidate_id, b$candidate_id)]
  sm$p_win_base <- b$p_win[match(sm$candidate_id, b$candidate_id)]
  sm$d_p_win <- sm$p_win - sm$p_win_base
  nm <- .fr_names()
  sm$name <- nm[sm$candidate_id]
  sm <- sm[order(-sm$p_win, -sm$p_qualify), c("candidate_id", "name", setdiff(names(sm), c("candidate_id", "name")))]
  rownames(sm) <- NULL
  attr(sm, "unmodelled_mass") <- attr(scen$summary, "unmodelled_mass")
  structure(list(summary = sm, pairings = scen$pairings, n_used = sum(keep), n_total = nrow(X),
                 as_of = smp$as_of, conditional = !is.null(finalists),
                 call = match.call()), class = "fr_scenario")
}

#' @export
print.fr_scenario <- function(x, ...) {
  .fr_demo_banner()
  cat(.tr("p_scen_title"), "\n", sep = "")
  cat("  ", deparse(x$call, width.cutoff = 100)[1], "\n", sep = "")
  cat("  ", .tr("data_as_of", .fmt_date(x$as_of)), if (.fr_lang() == "fr") " ; " else "; ", x$n_used, "/", x$n_total, " simulations",
      if (x$conditional) (if (.fr_lang() == "fr") " (conditionnel au duel choisi)" else " (conditional on the chosen pairing)"),
      "\n\n", sep = "")
  s <- x$summary
  s <- s[s$p_qualify >= 0.005 | s$p_win >= 0.005 | s$p_win_base >= 0.005, ]
  out <- data.frame(.fr_label(s$candidate_id), .fmt_pct(s$share_mean), .fmt_prob(s$p_qualify),
                    .fmt_prob(s$p_win_base), .fmt_prob(s$p_win), .fmt_pts(100 * s$d_p_win, 0))
  names(out) <- c(.tr("h_candidate"), .tr("h_share"), .tr("h_qualify"),
                  paste(.tr("h_win"), "-", .tr("h_baseline")), paste(.tr("h_win"), "-", .tr("h_scenario")),
                  .tr("h_change"))
  .fr_print_table(out)
  w <- attr(x$summary, "unmodelled_mass")
  if (!is.null(w) && w > 0.001) {
    cat("\n", if (.fr_lang() == "fr")
      sprintf("Note : %s de la probabilit\u00e9 de second tour repose sur des duels non couverts par le mod\u00e8le (valeur par d\u00e9faut).", .fmt_pct(100 * w))
      else sprintf("Note: %s of run-off probability rests on pairings the fit does not cover (default used).", .fmt_pct(100 * w)),
      "\n", sep = "")
  }
  cat("\n", .tr("p_scen_sub"), "\n", sep = "")
  invisible(x)
}

#' @export
plot.fr_scenario <- function(x, n = 6, ...) {
  s <- x$summary[order(-pmax(x$summary$p_win, x$summary$p_win_base)), ]
  s <- s[pmax(s$p_win, s$p_win_base) >= 0.005, ]           # leave out who has no chance in either
  s <- s[seq_len(min(n, nrow(s))), ]
  lev <- .fr_label(s$candidate_id)
  d <- data.frame(candidate = factor(rep(lev, 2), levels = rev(lev)),
                  which = factor(rep(c(.tr("h_baseline"), .tr("h_scenario")), each = nrow(s)),
                                 levels = c(.tr("h_scenario"), .tr("h_baseline"))),
                  p = c(s$p_win_base, s$p_win))
  ggplot2::ggplot(d, ggplot2::aes(x = .data$p, y = .data$candidate, fill = .data$which)) +
    ggplot2::geom_col(position = ggplot2::position_dodge(width = 0.8), width = 0.75) +
    ggplot2::geom_text(ggplot2::aes(label = .fmt_prob(.data$p)), position = ggplot2::position_dodge(width = 0.8),
                       hjust = -0.15, size = 3.3) +
    ggplot2::scale_fill_manual(values = stats::setNames(c("grey70", "#0072B2"), c(.tr("h_baseline"), .tr("h_scenario"))),
                               breaks = c(.tr("h_baseline"), .tr("h_scenario"))) +
    ggplot2::scale_x_continuous(labels = .lab_prob, limits = c(0, 1.08), breaks = seq(0, 1, 0.25)) +
    ggplot2::labs(title = .tr("p_scen_title"), subtitle = paste0(deparse(x$call, width.cutoff = 100)[1], "\n", .tr("p_scen_sub")),
                  x = .tr("p_prob"), y = NULL, caption = .fr_caption()) +
    .fr_theme()
}

# ---- internals -------------------------------------------------------------

.fr_sample <- function() {
  f <- file.path(fr_data_dir(), "simulation_sample.csv")
  if (!file.exists(f)) {
    stop("No simulation sample in the cache, so scenarios are unavailable. ",
         "The data source must provide simulation_sample.csv and sample_meta.json.", call. = FALSE)
  }
  d <- utils::read.csv(f, stringsAsFactors = FALSE)
  sims <- sort(unique(d$sim)); cands <- unique(d$candidate_id)
  S <- matrix(NA_real_, length(sims), length(cands), dimnames = list(NULL, cands))
  S[cbind(match(d$sim, sims), match(d$candidate_id, cands))] <- d$share
  S <- S / rowSums(S)                              # fractions summing to one (undo %, rounding)
  mf <- file.path(fr_data_dir(), "sample_meta.json")
  as_of <- if (file.exists(mf)) jsonlite::fromJSON(mf)$as_of else NA_character_
  list(S = S, as_of = as_of)
}

.fr_names <- function() {
  cd <- tryCatch(fr_candidates(), error = function(e) NULL)
  if (is.null(cd)) return(character())
  stats::setNames(cd$name, cd$candidate_id)
}

.fr_top2 <- function(X) {
  C <- X[, colnames(X) != "other", drop = FALSE]
  cn <- colnames(C)
  first <- max.col(C, ties.method = "first")
  C2 <- C; C2[cbind(seq_len(nrow(C)), first)] <- -Inf
  second <- max.col(C2, ties.method = "first")
  list(first = match(cn[first], colnames(X)), second = match(cn[second], colnames(X)))
}

# remove column `d`, redistribute its share to the other candidates
.fr_drop <- function(X, d, w = NULL) {
  gone <- X[, d]
  Y <- X[, colnames(X) != d, drop = FALSE]
  cn <- colnames(Y); recv <- cn != "other"
  if (is.null(w)) {
    W <- Y; W[, !recv] <- 0
    W <- W / rowSums(W)
  } else {
    bad <- setdiff(names(w), cn)
    if (length(bad)) stop("transfer for ", d, " names unknown recipients: ", paste(bad, collapse = ", "), call. = FALSE)
    if (any(w < 0) || sum(w) <= 0) stop("transfer weights must be non-negative and not all zero.", call. = FALSE)
    v <- stats::setNames(numeric(length(cn)), cn); v[names(w)] <- w / sum(w)
    W <- matrix(v, nrow(Y), length(cn), byrow = TRUE)
  }
  Y + gone * W
}

# change some candidates' support by `shift` (fractions), rescale the rest
.fr_shift <- function(X, shift) {
  delta <- shift / 100
  X <- X[, , drop = FALSE]
  tgt <- names(delta)
  new <- pmax(sweep(X[, tgt, drop = FALSE], 2, delta, "+"), 0)
  rest <- setdiff(colnames(X), tgt)
  scale <- (1 - rowSums(new)) / rowSums(X[, rest, drop = FALSE])
  if (any(scale < 0)) stop("`shift` pushes total support above 100%.", call. = FALSE)
  X[, tgt] <- new
  X[, rest] <- X[, rest, drop = FALSE] * scale
  X
}

# P(first beats second) from the run-off table, with a default for uncovered pairs
.fr_pwin <- function(a, b, ro, default) {
  key <- paste(a, b, sep = "|")
  fwd <- stats::setNames(ro$p_a_wins, paste(ro$candidate_a, ro$candidate_b, sep = "|"))
  rev <- stats::setNames(1 - ro$p_a_wins, paste(ro$candidate_b, ro$candidate_a, sep = "|"))
  tab <- c(fwd, rev)
  p <- unname(tab[key])
  list(p = ifelse(is.na(p), default, p), covered = !is.na(p))
}

.fr_summarise <- function(X, ro, default) {
  cn <- colnames(X); n <- nrow(X)
  top <- .fr_top2(X)
  f1 <- cn[top$first]; f2 <- cn[top$second]
  pw <- .fr_pwin(f1, f2, ro, default)
  cands <- cn[cn != "other"]
  p_first <- vapply(cands, function(k) mean(f1 == k), numeric(1))
  p_qual <- vapply(cands, function(k) mean(f1 == k | f2 == k), numeric(1))
  p_win <- vapply(cands, function(k) mean((f1 == k) * pw$p + (f2 == k) * (1 - pw$p)), numeric(1))
  sh <- 100 * X[, cands, drop = FALSE]
  q <- apply(sh, 2, stats::quantile, probs = c(0.05, 0.95), names = FALSE)
  out <- data.frame(candidate_id = cands, share_mean = colMeans(sh), share_q05 = q[1, ], share_q95 = q[2, ],
                    p_first = p_first, p_qualify = p_qual, p_win = p_win, row.names = NULL)
  attr(out, "unmodelled_mass") <- mean(!pw$covered)
  pr <- sort(table(paste(pmin(f1, f2), pmax(f1, f2), sep = "_vs_")) / n, decreasing = TRUE)
  list(summary = out, pairings = data.frame(pairing_id = names(pr), p_pairing = as.numeric(pr), row.names = NULL))
}
