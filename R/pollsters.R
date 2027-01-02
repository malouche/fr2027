# fr_pollsters(): how the pollsters compare. Needs the pollster tables of the
# data release (fr_update()); older releases do not have them.

# a table that may be missing from an older local copy
.fr_read_new <- function(name, dates = character()) {
  if (!file.exists(file.path(fr_data_dir(), paste0(name, ".csv")))) stop(.tr("need_update", name), call. = FALSE)
  .fr_read(name, dates)
}

.fr_keep <- function(x, ids, col = "candidate_id") if (is.null(ids)) x else x[x[[col]] %in% ids, , drop = FALSE]

#' Pollsters: house effects, agreement and scatter
#'
#' Compares the polling institutes. A *house effect* is how far an institute sits
#' above or below the average of all of them for a candidate, once the timing of
#' the polls is accounted for; it is flagged as *clear* when its 90% interval
#' excludes zero. The result also tells whether the institutes agree on the order
#' of the leaders, whether past polls scattered more than chance alone would, and
#' the latest poll of each institute.
#'
#' Derived from the published polls only (Wikipedia, CC BY-SA 4.0); it needs the
#' pollster tables of the data release, so run [fr_update()] if you get a message
#' that a table is missing.
#'
#' @param candidate Optional candidates (identifiers, names or short names) to
#'   keep in the house effects and the latest polls.
#' @return An object of class `fr_pollsters`: a list with the data frames
#'   `house`, `agreement`, `dispersion` and `latest`. It prints as a short
#'   report and has a [plot()] method.
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo(), quiet = TRUE)
#' fr_pollsters()
#' options(old)
#' @export
fr_pollsters <- function(candidate = NULL) {
  ids <- .fr_ids(candidate)
  h <- .fr_keep(.fr_read_new("pollster_house"), ids)
  structure(list(
    house = h,
    agreement = .fr_read_new("pollster_agreement"),
    dispersion = .fr_read_new("pollster_dispersion"),
    latest = .fr_keep(.fr_read_new("pollster_latest", "date"), ids),
    candidates = ids), class = "fr_pollsters")
}

#' @export
print.fr_pollsters <- function(x, ...) {
  .fr_demo_banner()
  cat(.tr("pol_title"), "\n", sep = "")
  h <- x$house[as.logical(x$house$clear), ]
  .fr_rule(.tr("pol_house"))
  if (nrow(h)) {
    h <- h[order(-abs(h$house)), ]
    h <- utils::head(h, 12)
    .fr_print_table(stats::setNames(data.frame(h$pollster, .fr_label(h$candidate_id), .fmt_pts(h$house),
                                               .fmt_interval(h$house_q05, h$house_q95)),
                                    c(.tr("h_pollster"), .tr("h_candidate"), .tr("h_house"), .tr("h_interval"))))
  } else cat(.tr("pol_house_none"), "\n", sep = "")

  a <- x$agreement
  a <- a[order(a$place), ]
  .fr_rule(.tr("pol_agree"))
  .fr_print_table(stats::setNames(data.frame(a$place, .fr_label(a$candidate_id), .fmt_pct(100 * a$share_pollsters, 0),
                                             .fmt_num(a$kendall_w, 2)),
                                  c(.tr("h_place"), .tr("h_candidate"), .tr("h_agree"), "W")))

  d <- x$dispersion
  .fr_rule(.tr("pol_disp"))
  for (cy in sort(unique(d$cycle))) {
    y <- d[d$cycle == cy, ]
    cat(.tr("pol_disp_line", cy, .fmt_num(stats::median(y$ratio_raw, na.rm = TRUE), 1),
            .fmt_num(stats::median(y$ratio_net, na.rm = TRUE), 1)), "\n", sep = "")
  }

  l <- x$latest
  .fr_rule(.tr("pol_latest"))
  for (p in unique(l$pollster)) {
    y <- l[l$pollster == p, ]
    y <- utils::head(y[order(-y$share), ], 3)
    cat(p, " (", .fmt_date(y$date[1]), ", n=", y$sample_size[1], "): ",
        paste0(.fr_label(y$candidate_id), " ", .fmt_pct(y$share, 0), collapse = ", "), "\n", sep = "")
  }
  cat("\n", .tr("pol_plot"), "\n", sep = "")
  invisible(x)
}

#' @param x A `fr_pollsters` object.
#' @param n Number of leading candidates to show (by place in the agreement
#'   table) when no candidate was chosen.
#' @param ... Ignored.
#' @rdname fr_pollsters
#' @export
plot.fr_pollsters <- function(x, n = 4, ...) {
  h <- x$house
  ids <- x$candidates %||% {
    a <- x$agreement[order(x$agreement$place), ]
    utils::head(unique(a$candidate_id[a$candidate_id %in% h$candidate_id]), n)
  }
  h <- h[h$candidate_id %in% ids, ]
  h$candidate <- factor(.fr_label(h$candidate_id), levels = .fr_label(ids))
  h$clear <- as.logical(h$clear)
  ggplot2::ggplot(h, ggplot2::aes(x = .data$house, y = .data$pollster, colour = .data$clear)) +
    ggplot2::geom_vline(xintercept = 0, colour = "grey60") +
    ggplot2::geom_linerange(ggplot2::aes(xmin = .data$house_q05, xmax = .data$house_q95), orientation = "y", linewidth = 0.7) +
    ggplot2::geom_point(size = 2) +
    ggplot2::facet_wrap(ggplot2::vars(.data$candidate)) +
    ggplot2::scale_colour_manual(values = c(`TRUE` = "#D55E00", `FALSE` = "grey55"), guide = "none") +
    ggplot2::labs(title = .tr("pol_p_title"), subtitle = .tr("pol_p_sub"), x = .tr("pol_p_x"), y = NULL,
                  caption = .fr_caption()) +
    .fr_theme()
}
