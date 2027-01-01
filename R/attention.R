# fr_attention(): Wikipedia page views of the candidates (CC0).

#' Public attention: Wikipedia page views of the candidates
#'
#' Daily views of each candidate's French and English Wikipedia article, the
#' candidate's share of the French views among the tracked candidates, and a flag
#' for unusual spikes. These are observed counts, not a poll and not a forecast:
#' attention is not voting intention, and a spike is often a news event.
#'
#' Source: Wikimedia pageviews (CC0). Needs the `attention` table of the data
#' release; run [fr_update()] if it is missing.
#'
#' @inheritParams fr_poll_average
#' @return A data frame: `date`, `candidate_id`, `views_fr`, `views_en`,
#'   `share_fr` (share of the French views among the tracked candidates, 0 to 1)
#'   and `spike_fr` (`TRUE` on an unusual day).
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo(), quiet = TRUE)
#' head(fr_attention("cand_a"))
#' options(old)
#' @export
fr_attention <- function(candidate = NULL, since = NULL, until = NULL) {
  x <- .fr_read_new("attention", "date")
  if (!is.null(candidate)) x <- x[x$candidate_id %in% .fr_ids(candidate), ]
  if (!is.null(since)) x <- x[x$date >= as.Date(since), ]
  if (!is.null(until)) x <- x[x$date <= as.Date(until), ]
  x$spike_fr <- as.logical(x$spike_fr)
  x[order(x$date, x$candidate_id), ]
}

#' Chart of public attention
#'
#' The 7-day average of the daily views of each candidate's French Wikipedia
#' article, as a ready-to-publish chart.
#'
#' @inheritParams fr_attention
#' @param n Number of candidates to show (the most viewed) when `candidate` is
#'   not given.
#' @return A `ggplot` object.
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo(), quiet = TRUE)
#' fr_plot_attention()
#' options(old)
#' @export
fr_plot_attention <- function(candidate = NULL, since = NULL, until = NULL, n = 6) {
  a <- fr_attention(candidate, since, until)
  ids <- .fr_ids(candidate) %||% {
    tot <- tapply(a$views_fr, a$candidate_id, sum)
    names(sort(tot, decreasing = TRUE))[seq_len(min(n, length(tot)))]
  }
  a <- a[a$candidate_id %in% ids, ]
  a <- do.call(rbind, lapply(split(a, a$candidate_id), function(d) {
    d <- d[order(d$date), ]
    d$avg <- as.numeric(stats::filter(d$views_fr, rep(1 / 7, 7), sides = 1))
    d
  }))
  a <- a[!is.na(a$avg), ]
  lev <- .fr_label(ids)
  a$candidate <- factor(.fr_label(a$candidate_id), levels = lev)
  col <- stats::setNames(.fr_colours(ids), lev)
  ggplot2::ggplot(a, ggplot2::aes(x = .data$date, y = .data$avg, colour = .data$candidate)) +
    ggplot2::geom_line(linewidth = 0.9) +
    ggplot2::scale_colour_manual(values = col) +
    ggplot2::scale_x_date(labels = .fmt_month) +
    ggplot2::scale_y_continuous(labels = function(v) .fmt_num(v, 0)) +
    ggplot2::labs(title = .tr("att_title"), subtitle = .tr("att_sub"), x = NULL, y = .tr("att_y"),
                  caption = .fr_caption(.tr("att_cap"))) +
    .fr_theme()
}
