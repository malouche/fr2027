#' Compare candidates
#'
#' Puts two or more candidates side by side, the way you would for an article
#' or a debate: where they stand in the poll average today and how that moved,
#' what the latest polls say, the forecast for election day, how often one
#' finishes ahead of the other in the simulated first round, and what happens if
#' they meet in the run-off.
#'
#' "Finishing ahead" comes from the joint sample of simulated election-day
#' results ([fr_scenario()] uses the same sample), so it accounts for the fact
#' that rivals' scores move together. The gap today is the difference of the
#' two poll averages.
#'
#' @param candidates Two or more candidates: identifiers, names or short names
#'   (see [fr_polls()]).
#' @param days Window, in days, for the change in the poll average and for the
#'   recent polls.
#' @return An object of class `fr_compare`, printed as a readable comparison in
#'   the language set by [fr_language()]. It is a list of data frames you can
#'   use directly:
#'   * `today`: latest poll average (`mean`, `q05`, `q95`) and its change over
#'     `days` (`change`, points);
#'   * `polls`: polls in the window: number, mean, minimum, maximum, and the
#'     latest poll (date, pollster, share);
#'   * `forecast`: election-day forecast (`extended` marks a candidate outside the
#'     reference line-up; share and 90% interval, chances of
#'     finishing first, reaching the run-off and being elected);
#'   * `head_to_head`: one row per pair: `p_a_ahead` (share of simulations in
#'     which `a` finishes ahead of `b`), the election-day gap in points (`gap`,
#'     `gap_q05`, `gap_q95`) and the gap today (`gap_today`);
#'   * `runoff`: one row per pair: chance of that run-off, chance that `a` wins
#'     it, the polled run-off share of `a` and whether the pairing was polled.
#'
#'   `plot()` draws the candidates' poll averages and polls.
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo(), quiet = TRUE)     # fictional demo data
#' x <- fr_compare(c("cand_a", "cand_c"))
#' x
#' x$head_to_head
#' plot(x)
#' fr_compare(c("A", "B", "C"))           # short names work too
#' options(old)
#' @export
fr_compare <- function(candidates, days = 30) {
  cd <- fr_candidates()
  ids <- unique(.fr_ids(candidates, cd))
  if (length(ids) < 2) stop("Give at least two different candidates to compare.", call. = FALSE)
  days <- as.integer(days)

  # today: poll average
  pa <- fr_poll_average()
  last <- max(pa$date)
  now <- pa[pa$date == last & pa$candidate_id %in% ids, ]
  ch <- .fr_avg_change(pa, days)
  today <- data.frame(candidate_id = ids, date = last,
                      mean = now$mean[match(ids, now$candidate_id)],
                      q05 = now$q05[match(ids, now$candidate_id)],
                      q95 = now$q95[match(ids, now$candidate_id)],
                      change = ch$change[match(ids, ch$candidate_id)], row.names = NULL)

  # recent polls
  po <- fr_polls(since = last - days)
  polls <- do.call(rbind, lapply(ids, function(k) {
    p <- po[po$candidate_id == k, ]
    if (!nrow(p)) {
      return(data.frame(candidate_id = k, n_polls = 0L, mean = NA_real_, min = NA_real_, max = NA_real_,
                        latest_date = as.Date(NA), latest_pollster = NA_character_, latest_share = NA_real_))
    }
    p <- p[order(p$fieldwork_end), ]
    # one value per wave: average the hypotheses of a wave
    w <- stats::aggregate(share ~ wave_id + fieldwork_end + pollster, data = p, FUN = mean)
    w <- w[order(w$fieldwork_end), ]
    data.frame(candidate_id = k, n_polls = nrow(w), mean = mean(w$share), min = min(w$share),
               max = max(w$share), latest_date = w$fieldwork_end[nrow(w)],
               latest_pollster = w$pollster[nrow(w)], latest_share = w$share[nrow(w)])
  }))
  rownames(polls) <- NULL

  # election-day forecast
  fw <- .fr_forecast_wide()
  forecast <- fw[match(ids, fw$candidate_id), ]
  forecast$candidate_id <- ids
  rownames(forecast) <- NULL
  # a candidate outside the reference line-up is forecast in the line-up that
  # adds them to it ("core+<id>")
  forecast$extended <- FALSE
  all_fc <- fr_forecast(source = "polls")
  for (k in which(is.na(forecast$share))) {
    y <- all_fc[all_fc$candidate_id == ids[k] & all_fc$lineup == paste0("core+", ids[k]), ]
    if (!nrow(y)) next
    v <- function(t, col = "value") { z <- y[[col]][y$target == t]; if (length(z)) z[1] else NA_real_ }
    forecast$share[k] <- v("share")
    forecast$share_q05[k] <- v("share", "q05")
    forecast$share_q95[k] <- v("share", "q95")
    forecast$p_first[k] <- v("first")
    forecast$p_qualify[k] <- v("qualify")
    forecast$p_win[k] <- v("win")
    forecast$forecast_date[k] <- max(y$forecast_date)
    forecast$extended[k] <- TRUE
  }

  # pairs
  pairs <- utils::combn(ids, 2, simplify = FALSE)
  smp <- tryCatch(.fr_sample(), error = function(e) NULL)
  head_to_head <- do.call(rbind, lapply(pairs, function(pr) {
    a <- pr[1]; b <- pr[2]
    gt <- today$mean[today$candidate_id == a] - today$mean[today$candidate_id == b]
    if (!is.null(smp) && all(pr %in% colnames(smp$S))) {
      g <- 100 * (smp$S[, a] - smp$S[, b])
      data.frame(a = a, b = b, p_a_ahead = mean(g > 0), gap = mean(g),
                 gap_q05 = stats::quantile(g, 0.05, names = FALSE),
                 gap_q95 = stats::quantile(g, 0.95, names = FALSE), gap_today = gt)
    } else {
      data.frame(a = a, b = b, p_a_ahead = NA_real_, gap = NA_real_, gap_q05 = NA_real_,
                 gap_q95 = NA_real_, gap_today = gt)
    }
  }))

  ro <- fr_runoff()
  rs <- tryCatch(.fr_read("runoff_share", "date"), error = function(e) NULL)
  runoff <- do.call(rbind, lapply(pairs, function(pr) {
    a <- pr[1]; b <- pr[2]
    i <- which((ro$candidate_a == a & ro$candidate_b == b) | (ro$candidate_a == b & ro$candidate_b == a))
    out <- data.frame(a = a, b = b, p_pairing = NA_real_, p_a_wins = NA_real_, share_a = NA_real_,
                      share_a_q05 = NA_real_, share_a_q95 = NA_real_, polled = NA)
    if (length(i)) {
      r <- ro[i[1], ]
      flip <- r$candidate_a != a
      out$p_pairing <- r$p_pairing
      out$p_a_wins <- if (flip) r$p_b_wins else r$p_a_wins
      out$polled <- as.logical(r$polled)
    }
    if (!is.null(rs)) {
      j <- which((rs$candidate_a == a & rs$candidate_b == b) | (rs$candidate_a == b & rs$candidate_b == a))
      if (length(j)) {
        r <- rs[j, ]; r <- r[r$date == max(r$date), ][1, ]
        if (r$candidate_a == a) {
          out$share_a <- r$share_a; out$share_a_q05 <- r$share_a_q05; out$share_a_q95 <- r$share_a_q95
        } else {
          out$share_a <- 100 - r$share_a; out$share_a_q05 <- 100 - r$share_a_q95; out$share_a_q95 <- 100 - r$share_a_q05
        }
      }
    }
    out
  }))

  structure(list(candidates = ids, days = days, today = today, polls = polls, forecast = forecast,
                 head_to_head = head_to_head, runoff = runoff, as_of = .fr_as_of()),
            class = "fr_compare")
}

#' @export
print.fr_compare <- function(x, ...) {
  lab <- function(ids) .fr_label(ids)
  .fr_demo_banner()
  nm <- lab(x$candidates)
  nm <- if (length(nm) > 2) paste0(paste(nm[-length(nm)], collapse = ", "), .tr("cmp_and"), nm[length(nm)]) else
    paste(nm, collapse = .tr("cmp_and"))
  cat(.tr("cmp_title", nm), "\n", sep = "")

  t <- x$today
  .fr_rule(.tr("cmp_today", .fmt_date(t$date[1]), x$days))
  out <- data.frame(lab(t$candidate_id), .fmt_pct(t$mean), .fmt_interval(t$q05, t$q95), .fmt_pts(t$change))
  names(out) <- c(.tr("h_candidate"), .tr("h_avg"), .tr("h_interval"), .tr("h_change"))
  .fr_print_table(out)

  p <- x$polls
  .fr_rule(.tr("cmp_polls", x$days))
  latest <- ifelse(is.na(p$latest_share), "-",
                   paste0(.fmt_pct(p$latest_share, 0), " (", p$latest_pollster, ", ", .fmt_date(p$latest_date), ")"))
  out <- data.frame(lab(p$candidate_id), p$n_polls, .fmt_pct(p$mean),
                    ifelse(is.na(p$min), "-", paste0(.fmt_num(p$min, 0), "-", .fmt_num(p$max, 0))), latest)
  names(out) <- c(.tr("h_candidate"), .tr("h_polls"), .tr("h_avg"), .tr("h_range"), .tr("h_latest"))
  .fr_print_table(out)

  f <- x$forecast
  .fr_rule(.tr("cmp_forecast"))
  out <- data.frame(lab(f$candidate_id), .fmt_pct(f$share), .fmt_interval(f$share_q05, f$share_q95),
                    .fmt_prob(f$p_first), .fmt_prob(f$p_qualify), .fmt_prob(f$p_win))
  names(out) <- c(.tr("h_candidate"), .tr("h_share"), .tr("h_interval"), .tr("h_first"), .tr("h_qualify"), .tr("h_win"))
  .fr_print_table(out)
  if (any(f$extended)) cat(.tr("cmp_extended", paste(lab(f$candidate_id[f$extended]), collapse = ", ")), "\n", sep = "")

  h <- x$head_to_head
  .fr_rule(.tr("cmp_h2h"))
  for (i in seq_len(nrow(h))) {
    r <- h[i, ]
    if (is.na(r$p_a_ahead)) {
      cat(if (any(f$extended)) .tr("cmp_h2h_outside", lab(r$a), lab(r$b)) else .tr("cmp_h2h_none"), "\n", sep = "")
      next
    }
    # say it from the side of the one more often ahead
    if (r$p_a_ahead < 0.5) {
      r <- data.frame(a = r$b, b = r$a, p_a_ahead = 1 - r$p_a_ahead, gap = -r$gap,
                      gap_q05 = -r$gap_q95, gap_q95 = -r$gap_q05, gap_today = -r$gap_today)
    }
    cat(.tr("cmp_h2h_line", lab(r$a), lab(r$b), .fmt_prob(r$p_a_ahead), .fmt_pts(r$gap),
            .fmt_interval(r$gap_q05, r$gap_q95), .fmt_pts(r$gap_today)), "\n", sep = "")
  }

  ro <- x$runoff
  .fr_rule(.tr("cmp_runoff"))
  for (i in seq_len(nrow(ro))) {
    r <- ro[i, ]
    if (is.na(r$p_a_wins)) { cat(.tr("cmp_runoff_none", lab(r$a), lab(r$b)), "\n", sep = ""); next }
    fav <- if (r$p_a_wins >= 0.5) r$a else r$b
    pf <- max(r$p_a_wins, 1 - r$p_a_wins)
    extra <- if (!is.na(r$share_a)) {
      s <- if (fav == r$a) c(r$share_a, r$share_a_q05, r$share_a_q95) else c(100 - r$share_a, 100 - r$share_a_q95, 100 - r$share_a_q05)
      .tr("cmp_runoff_share", .fmt_pct(s[1]), .fmt_interval(s[2], s[3]))
    } else ""
    if (isFALSE(r$polled)) extra <- paste0(extra, .tr("cmp_unpolled"))
    cat(.tr("cmp_runoff_line", lab(r$a), lab(r$b), .fmt_prob(r$p_pairing), lab(fav), .fmt_prob(pf), extra), "\n", sep = "")
  }
  cat("\n", .tr("modelled"), " ", .tr("cmp_plot"), "\n", sep = "")
  invisible(x)
}

#' @export
plot.fr_compare <- function(x, since = NULL, ...) {
  since <- since %||% (x$today$date[1] - 180)
  fr_plot_polls(x$candidates, since = since, ...)
}
