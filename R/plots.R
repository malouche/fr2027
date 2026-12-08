#' Charts ready for an article
#'
#' Each function returns a [ggplot2::ggplot()] object in the candidates' own
#' colours, with titles and axis labels in the language set by
#' [fr_language()] and a caption that credits the sources and gives the date of
#' the data, as the licence requires. Print it to see it, save it with
#' [ggplot2::ggsave()], or add layers and themes as with any ggplot.
#'
#' * `fr_plot_polls()`: the poll average with its 90% interval, and the
#'   individual polls as dots.
#' * `fr_plot_forecast()`: the election-day forecast for every candidate: the
#'   projected first-round share with its interval, or the chance of finishing
#'   first, reaching the run-off or being elected.
#' * `fr_plot_history()`: how the forecast has moved over time.
#' * `fr_plot_runoff()`: the most likely run-off pairings and their favourite.
#'
#' With the demo data the caption says the data are fictional.
#'
#' @param candidates Candidates to show (identifiers or names, see
#'   [fr_polls()]). `NULL` shows the leading candidates (`n` of them).
#' @param since,until Optional dates bounding the period shown.
#' @param points Show the individual polls as dots?
#' @param n Number of candidates (or pairings) shown when `candidates` is `NULL`.
#'   `fr_plot_polls()` also keeps the candidate who rose most in 30 days.
#' @param target For `fr_plot_forecast()`: `"share"` (first-round share),
#'   `"first"`, `"qualify"` (reach the run-off) or `"win"` (be elected). For
#'   `fr_plot_history()` the same choices.
#' @return A ggplot object.
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo(), quiet = TRUE)     # fictional demo data
#' fr_plot_polls(c("cand_a", "cand_b", "cand_c"))
#' fr_plot_forecast("share")
#' fr_plot_forecast("win")
#' fr_plot_history("qualify")
#' fr_plot_runoff()
#' fr_language("fr"); fr_plot_forecast("qualify"); fr_language("en")
#' options(old)
#' @name fr_plot
NULL

#' @rdname fr_plot
#' @export
fr_plot_polls <- function(candidates = NULL, since = NULL, until = NULL, points = TRUE, n = 8) {
  pa <- fr_poll_average(since = since, until = until)
  ids <- .fr_ids(candidates) %||% {
    last <- pa[pa$date == max(pa$date), ]
    .fr_leading(last$candidate_id[order(-last$mean)], n, pa)
  }
  pa <- pa[pa$candidate_id %in% ids, ]
  lev <- .fr_label(ids)
  pa$candidate <- factor(.fr_label(pa$candidate_id), levels = lev)
  col <- stats::setNames(.fr_colours(ids), lev)
  g <- ggplot2::ggplot(pa, ggplot2::aes(x = .data$date, colour = .data$candidate, fill = .data$candidate))
  if (points) {
    po <- fr_polls(candidate = ids, since = since %||% min(pa$date), until = until)
    if (nrow(po)) {
      po$candidate <- factor(.fr_label(po$candidate_id), levels = lev)
      g <- g + ggplot2::geom_point(data = po, ggplot2::aes(x = .data$fieldwork_end, y = .data$share),
                                   alpha = 0.35, size = 1.3, shape = 16, inherit.aes = FALSE,
                                   colour = col[as.character(po$candidate)])
    }
  }
  g + ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$q05, ymax = .data$q95), alpha = 0.15, colour = NA) +
    ggplot2::geom_line(ggplot2::aes(y = .data$mean), linewidth = 0.9) +
    ggplot2::scale_colour_manual(values = col) + ggplot2::scale_fill_manual(values = col) +
    ggplot2::scale_x_date(labels = .fmt_month) +
    ggplot2::scale_y_continuous(labels = .lab_pct) +
    ggplot2::labs(title = .tr("p_polls_title"), subtitle = if (points) .tr("p_polls_sub") else .tr("p_polls_sub_nopts"),
                  x = NULL, y = .tr("p_y_share"), caption = .fr_caption()) +
    .fr_theme()
}

#' @rdname fr_plot
#' @export
fr_plot_forecast <- function(target = c("share", "qualify", "win", "first"), n = 12) {
  target <- match.arg(target)
  fw <- .fr_forecast_wide(extended = TRUE)
  cap <- function(f) paste(c(.fr_caption(), if (any(f$extended)) strwrap(.fr_star_note(f), 110)), collapse = "\n")
  if (target == "share") {
    fw <- utils::head(fw[order(-fw$share), ], n)
    fw$candidate <- factor(.fr_star(fw), levels = rev(.fr_star(fw)))
    col <- stats::setNames(.fr_colours(fw$candidate_id), .fr_star(fw))
    return(ggplot2::ggplot(fw, ggplot2::aes(y = .data$candidate, colour = .data$candidate)) +
      ggplot2::geom_linerange(ggplot2::aes(xmin = .data$share_q05, xmax = .data$share_q95), linewidth = 3, alpha = 0.35) +
      ggplot2::geom_point(ggplot2::aes(x = .data$share), size = 3) +
      ggplot2::geom_text(ggplot2::aes(x = .data$share_q95, label = .fmt_pct(.data$share)), hjust = -0.25,
                         size = 3.3, colour = "grey20") +
      ggplot2::scale_colour_manual(values = col, guide = "none") +
      ggplot2::scale_x_continuous(labels = .lab_pct, expand = ggplot2::expansion(mult = c(0.02, 0.12))) +
      ggplot2::labs(title = .tr("p_fc_share"), subtitle = .tr("p_fc_share_sub"), x = .tr("p_y_share"), y = NULL,
                    caption = cap(fw)) +
      .fr_theme())
  }
  col_p <- c(first = "p_first", qualify = "p_qualify", win = "p_win")[[target]]
  fw$p <- fw[[col_p]]
  fw <- utils::head(fw[order(-fw$p), ], n)
  fw$candidate <- factor(.fr_star(fw), levels = rev(.fr_star(fw)))
  col <- stats::setNames(.fr_colours(fw$candidate_id), .fr_star(fw))
  ggplot2::ggplot(fw, ggplot2::aes(x = .data$p, y = .data$candidate, fill = .data$candidate)) +
    ggplot2::geom_col(width = 0.7) +
    ggplot2::geom_text(ggplot2::aes(label = .fmt_prob(.data$p)), hjust = -0.15, size = 3.3, colour = "grey20") +
    ggplot2::scale_fill_manual(values = col, guide = "none") +
    ggplot2::scale_x_continuous(labels = .lab_prob, limits = c(0, 1.1), breaks = seq(0, 1, 0.25)) +
    ggplot2::labs(title = .tr(paste0("p_fc_", target)), subtitle = .tr("p_fc_prob_sub"), x = .tr("p_prob"), y = NULL,
                  caption = cap(fw)) +
    .fr_theme()
}

#' @rdname fr_plot
#' @export
fr_plot_history <- function(target = c("win", "qualify", "first", "share"), candidates = NULL,
                            since = NULL, until = NULL, n = 6) {
  target <- match.arg(target)
  h <- fr_forecast_history(since = since, until = until)
  if ("lineup" %in% names(h)) h <- h[h$lineup == .fr_lineup(h), ]
  col_v <- c(first = "p_first", qualify = "p_qualify", win = "p_win", share = "share_mean")[[target]]
  h$v <- h[[col_v]]
  ids <- .fr_ids(candidates) %||% {
    last <- h[h$date == max(h$date), ]
    utils::head(last$candidate_id[order(-last$v)], n)
  }
  h <- h[h$candidate_id %in% ids, ]
  lev <- .fr_label(ids)
  h$candidate <- factor(.fr_label(h$candidate_id), levels = lev)
  col <- stats::setNames(.fr_colours(ids), lev)
  ttl <- c(first = "p_fc_first", qualify = "p_fc_qualify", win = "p_fc_win", share = "p_y_share")[[target]]
  g <- ggplot2::ggplot(h, ggplot2::aes(x = .data$date, y = .data$v, colour = .data$candidate))
  if (target == "share") {
    g <- g + ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$share_q05, ymax = .data$share_q95, fill = .data$candidate),
                                  alpha = 0.12, colour = NA) +
      ggplot2::scale_fill_manual(values = col, guide = "none") +
      ggplot2::scale_y_continuous(labels = .lab_pct)
  } else {
    g <- g + ggplot2::scale_y_continuous(labels = .lab_prob, limits = c(0, 1))
  }
  g + ggplot2::geom_line(linewidth = 0.9) +
    ggplot2::scale_colour_manual(values = col) +
    ggplot2::scale_x_date(labels = .fmt_month) +
    ggplot2::labs(title = .tr("p_hist_title", .tr(ttl)), subtitle = .tr("p_fc_prob_sub"), x = NULL,
                  y = if (target == "share") .tr("p_y_share") else .tr("p_prob"), caption = .fr_caption()) +
    .fr_theme()
}

#' @rdname fr_plot
#' @export
fr_plot_runoff <- function(n = 8) {
  ro <- utils::head(fr_runoff(), n)
  fav <- ifelse(ro$p_a_wins >= 0.5, ro$candidate_a, ro$candidate_b)
  ro$pairing <- paste(.fr_label(ro$candidate_a), .tr("p_vs"), .fr_label(ro$candidate_b))
  ro$pairing <- factor(ro$pairing, levels = rev(ro$pairing))
  ro$label <- paste0(.fr_label(fav), " ", .fmt_prob(pmax(ro$p_a_wins, ro$p_b_wins)),
                     ifelse(as.logical(ro$polled), "", paste0(" (", .tr("p_unpolled"), ")")))
  ro$fav <- .fr_label(fav)
  favs <- unique(fav)
  col <- stats::setNames(.fr_colours(favs), .fr_label(favs))
  ggplot2::ggplot(ro, ggplot2::aes(x = .data$p_pairing, y = .data$pairing, fill = .data$fav)) +
    ggplot2::geom_col(width = 0.7, alpha = 0.85) +
    ggplot2::geom_text(ggplot2::aes(label = .data$label), hjust = -0.05, size = 3.2, colour = "grey20") +
    ggplot2::scale_fill_manual(values = col, guide = "none") +
    ggplot2::scale_x_continuous(labels = .lab_prob, expand = ggplot2::expansion(mult = c(0, 0.6))) +
    ggplot2::labs(title = .tr("p_runoff_title"), subtitle = .tr("p_runoff_sub"), x = .tr("p_runoff_x"), y = NULL,
                  caption = .fr_caption()) +
    .fr_theme()
}
