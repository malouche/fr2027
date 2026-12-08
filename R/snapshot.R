#' The race at a glance
#'
#' A short brief, like the "In short" panel of the project's dashboard: days to
#' the vote, the forecast for the leading candidates, the most likely run-off,
#' who moved in the poll average, and how many polls came out recently. A
#' candidate whom only some polls include is marked with a star. Printed
#' in the language set by [fr_language()].
#'
#' @param n Number of candidates to show, by projected first-round share. The
#'   one whose poll average rose most in 30 days is always shown.
#' @param days Window, in days, for the movers and the recent polls.
#' @return An object of class `fr_snapshot` (a list: `as_of`, `days_left`,
#'   `forecast`, `runoff`, `moves`, `polls`), printed as a brief.
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo(), quiet = TRUE)     # fictional demo data
#' fr_snapshot()
#' fr_language("fr"); fr_snapshot(); fr_language("en")
#' options(old)
#' @export
fr_snapshot <- function(n = 10, days = 14) {
  fw <- .fr_forecast_wide(extended = TRUE)
  fw <- fw[order(-fw$share), ]
  as_of <- max(fw$forecast_date)

  ro <- fr_runoff()
  ro <- ro[order(-ro$p_pairing), ][1, ]

  pa <- fr_poll_average()
  moves <- .fr_avg_change(pa, days)
  moves <- moves[order(-moves$change), ]

  po <- fr_polls(since = max(pa$date) - days)
  polls <- list(n = length(unique(po$wave_id)), institutes = length(unique(po$pollster)),
                latest = if (nrow(po)) max(po$fieldwork_end) else as.Date(NA))

  structure(list(as_of = as_of, days_left = as.integer(.fr_first_round - Sys.Date()),
                 forecast = fw[fw$candidate_id %in% .fr_leading(fw$candidate_id, n), ], runoff = ro, moves = moves, polls = polls, days = days),
            class = "fr_snapshot")
}

#' @export
print.fr_snapshot <- function(x, ...) {
  .fr_demo_banner()
  cat(.tr("snap_title"), " - ", .tr("data_as_of", .fmt_date(x$as_of)), "\n", sep = "")
  cat(.tr("snap_dates", .fmt_date(.fr_first_round), max(x$days_left, 0L), .fmt_date(.fr_runoff_day)), "\n", sep = "")

  .fr_rule(.tr("snap_forecast"))
  f <- x$forecast
  out <- data.frame(.fr_star(f), .fmt_pct(f$share), .fmt_interval(f$share_q05, f$share_q95),
                    .fmt_prob(f$p_qualify), .fmt_prob(f$p_win))
  names(out) <- c(.tr("h_candidate"), .tr("h_share"), .tr("h_interval"), .tr("h_qualify"), .tr("h_win"))
  .fr_print_table(out)
  if (any(f$extended)) cat(.fr_star_note(f), "\n", sep = "")

  r <- x$runoff
  if (nrow(r)) {
    fav <- if (r$p_a_wins >= 0.5) r$candidate_a else r$candidate_b
    cat("\n", .tr("snap_runoff", .fr_label(r$candidate_a), .fr_label(r$candidate_b), .fmt_prob(r$p_pairing),
                  .fr_label(fav), .fmt_prob(max(r$p_a_wins, r$p_b_wins))), "\n", sep = "")
  }

  m <- x$moves
  .fr_rule(.tr("snap_moves", x$days))
  fmt <- function(d) if (!nrow(d)) .tr("snap_none") else
    paste0(.fr_label(d$candidate_id), " ", .fmt_pts(d$change), collapse = ", ")
  cat(.tr("snap_up", fmt(m[m$change >= 1, ])), "\n", sep = "")
  cat(.tr("snap_down", fmt(m[m$change <= -1, ][order(m$change[m$change <= -1]), ])), "\n", sep = "")

  p <- x$polls
  cat("\n", if (p$n) .tr("snap_polls", p$n, p$institutes, x$days, .fmt_date(p$latest)) else .tr("snap_nopolls", x$days),
      "\n", sep = "")
  cat("\n", .tr("modelled"), "\n", .tr("snap_more"), "\n", sep = "")
  invisible(x)
}

# change of each candidate's poll average over `days`
.fr_avg_change <- function(pa, days) {
  last <- max(pa$date)
  prev <- pa$date[pa$date <= last - days]
  then_d <- if (length(prev)) max(prev) else min(pa$date)
  now <- pa[pa$date == last, ]
  then <- pa[pa$date == then_d, ]
  data.frame(candidate_id = now$candidate_id, mean = now$mean,
             change = now$mean - then$mean[match(now$candidate_id, then$candidate_id)], row.names = NULL)
}
