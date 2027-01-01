# fr_trend(): momentum of the poll averages. Polls only; needs the dynamics and
# changes tables of the data release.

#' Momentum: who is rising, who is falling, and how fast
#'
#' Reads the direction and the speed of the poll average over the last two weeks,
#' with the uncertainty: the speed in points per week, the chance that the
#' candidate is really rising, whether the chances of qualifying or winning are
#' moving faster than usual, how the poll average changed over 7, 14 and 30 days,
#' and whether the order of two neighbouring candidates could still change before
#' the election.
#'
#' Derived from the published polls only. A "clear" move is one that goes beyond
#' the polling noise; most week-to-week moves are not.
#'
#' @param candidate Optional candidates (identifiers, names or short names).
#'   The default keeps the `n` highest in the poll average. Speed and order
#'   are computed for the reference line-up only; a candidate whom only
#'   some polls include appears in the table of changes, with a note.
#' @param n How many candidates to keep when `candidate` is not given. The one
#'   whose poll average rose most in 30 days is always kept.
#' @return An object of class `fr_trend`: a list with the data frames `speed`,
#'   `chances`, `switch` and `changes`. It prints as a short report and has a
#'   [plot()] method.
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo(), quiet = TRUE)
#' fr_trend()
#' fr_trend(c("cand_a", "cand_b"))
#' options(old)
#' @export
fr_trend <- function(candidate = NULL, n = 10) {
  # the release holds several windows (and a with/without-error variant of the
  # switch table); the report uses the 14-day window and the with-error odds
  win <- function(x) {
    if (!"window_days" %in% names(x)) return(x)
    w <- if (14 %in% x$window_days) 14 else min(x$window_days)
    x[x$window_days == w, ]
  }
  sp <- win(.fr_read_new("dynamics_speed", "through"))
  sw <- .fr_read_new("dynamics_switch", "date")
  if ("with_error" %in% names(sw)) sw <- sw[as.logical(sw$with_error), ]
  ch <- .fr_read_new("changes", c("date_from", "date_to"))
  ch <- ch[ch$metric == "poll_average", ]
  # rank on the poll average, which covers every candidate; speed, chances and
  # order exist only for the reference line-up
  now <- ch[ch$window_days == min(ch$window_days), ]
  now <- now$candidate_id[order(-now$value_to)]
  ids <- .fr_ids(candidate) %||% .fr_leading(now, n)
  ids <- c(intersect(now, ids), setdiff(ids, now))
  structure(list(
    speed = .fr_keep(sp, ids)[order(-.fr_keep(sp, ids)$level), ],
    chances = .fr_keep(win(.fr_read_new("dynamics_chances", "date")), ids),
    switch = sw[sw$ahead %in% ids & sw$behind %in% ids, ],
    changes = .fr_keep(ch, ids),
    candidates = ids), class = "fr_trend")
}

#' @export
print.fr_trend <- function(x, ...) {
  .fr_demo_banner()
  cat(.tr("trd_title"), "\n", sep = "")

  ch <- x$changes
  if (nrow(ch)) {
    wins <- sort(unique(ch$window_days))
    ord <- x$candidates
    .fr_rule(.tr("trd_changes"))
    out <- data.frame(.fr_label(ord), stringsAsFactors = FALSE)
    for (w in wins) {
      r <- ch[ch$window_days == w, ]
      r <- r[match(ord, r$candidate_id), ]
      out[[.tr("trd_win", w)]] <- ifelse(is.na(r$delta), "-",
                                         paste0(.fmt_pts(r$delta), ifelse(as.logical(r$clear), " *", "")))
    }
    names(out)[1] <- .tr("h_candidate")
    .fr_print_table(out)
  }

  outside <- setdiff(x$candidates, x$speed$candidate_id)
  if (length(outside)) cat("\n", .tr("trd_outside", paste(.fr_label(outside), collapse = ", ")), "\n", sep = "")

  if (nrow(x$speed)) {
    s <- x$speed
    .fr_rule(.tr("trd_speed", s$window_days[1], .fmt_date(max(s$through))))
    .fr_print_table(stats::setNames(
      data.frame(.fr_label(s$candidate_id), .fmt_pct(s$level), .fmt_pts(s$speed, 2),
                 .fmt_interval(s$speed_lo, s$speed_hi, 2), .fmt_prob(s$p_rising)),
      c(.tr("h_candidate"), .tr("h_level"), .tr("h_speed"), .tr("h_interval"), .tr("h_rising"))))
  }

  if (nrow(x$chances)) {
    c2 <- x$chances
    .fr_rule(.tr("trd_pace"))
    c2 <- c2[c2$pace != "usual", ]
    if (nrow(c2)) {
      c2 <- c2[order(c2$quantity, -c2$p_now), ]
      .fr_print_table(stats::setNames(
        data.frame(.fr_label(c2$candidate_id), vapply(c2$quantity, function(q) .tr(paste0("q_", q)), ""),
                   .fmt_prob(c2$p_now), vapply(c2$pace, function(p) .tr(paste0("pace_", gsub(" ", "_", p))), "")),
        c(.tr("h_candidate"), .tr("h_quantity"), .tr("h_chance"), .tr("h_pace"))))
    } else cat(.tr("trd_pace_none"), "\n", sep = "")
  }

  w <- x$switch
  if (nrow(w)) {
    .fr_rule(.tr("trd_switch"))
    for (i in seq_len(nrow(w))) {
      r <- w[i, ]
      catch <- if (!is.na(r$weeks_to_catch)) .tr("trd_catch", .fmt_num(r$weeks_to_catch, 0)) else .tr("trd_nocatch")
      cat(.tr("trd_switch_line", .fr_label(r$ahead), .fr_label(r$behind), .fmt_num(r$gap_now, 1),
              .fmt_prob(r$p_behind_ahead), .fr_label(r$behind), catch), "\n", sep = "")
    }
  }
  cat("\n", .tr("trd_plot"), "\n", sep = "")
  invisible(x)
}

#' @param x A `fr_trend` object.
#' @param ... Ignored.
#' @rdname fr_trend
#' @export
plot.fr_trend <- function(x, ...) {
  s <- x$speed
  if (!nrow(s)) stop(.tr("trd_outside", paste(.fr_label(x$candidates), collapse = ", ")), call. = FALSE)
  s$candidate <- factor(.fr_label(s$candidate_id), levels = rev(.fr_label(s$candidate_id)))
  col <- stats::setNames(.fr_colours(s$candidate_id), as.character(s$candidate))
  ggplot2::ggplot(s, ggplot2::aes(x = .data$speed, y = .data$candidate, colour = .data$candidate)) +
    ggplot2::geom_vline(xintercept = 0, colour = "grey60") +
    ggplot2::geom_linerange(ggplot2::aes(xmin = .data$speed_lo, xmax = .data$speed_hi), orientation = "y", linewidth = 0.9) +
    ggplot2::geom_point(size = 2.5) +
    ggplot2::scale_colour_manual(values = col, guide = "none") +
    ggplot2::labs(title = .tr("trd_p_title"), subtitle = .tr("trd_p_sub", s$window_days[1]),
                  x = .tr("trd_p_x"), y = NULL, caption = .fr_caption()) +
    .fr_theme()
}
