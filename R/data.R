#' Candidates
#'
#' The candidate master table: identifier, name, party, status, political bloc
#' and the line-up the candidate belongs to. Use the identifiers in the other
#' functions.
#' @return A data frame.
#' @export
fr_candidates <- function() .fr_read("candidates")

#' National first-round voting-intention polls
#'
#' One row per poll wave, hypothesis and candidate (long format). Source: the
#' Wikipedia poll tables (CC BY-SA 4.0), see [fr_sources()].
#'
#' @param candidate Optional vector of candidates: identifiers (`"lepen_marine"`),
#'   names (`"Marine Le Pen"`) or short names (`"Le Pen"`), in any case, with or
#'   without accents. An unambiguous part of a name also works (`"melenchon"`).
#' @param pollster Optional vector of pollster names.
#' @param since,until Optional dates (`Date` or `"YYYY-MM-DD"`) bounding the
#'   fieldwork end date.
#' @return A data frame with `fieldwork_end`, `pollster`, `sample_size`,
#'   `wave_id`, `hypothesis_id`, `candidate_id`, `share` (%).
#' @export
fr_polls <- function(candidate = NULL, pollster = NULL, since = NULL, until = NULL) {
  x <- .fr_read("polls_observed", c("fieldwork_end", "fieldwork_start"))
  if (!is.null(candidate)) x <- x[.fr_match(x$candidate_id, .fr_ids(candidate)), ]
  if (!is.null(pollster)) x <- x[.fr_match(x$pollster, pollster, "pollster"), ]
  if (!is.null(since)) x <- x[x$fieldwork_end >= as.Date(since), ]
  if (!is.null(until)) x <- x[x$fieldwork_end <= as.Date(until), ]
  x[order(x$fieldwork_end, x$pollster, x$candidate_id), ]
}

#' Poll average (state-space model)
#'
#' Daily posterior mean, standard deviation and 90% interval of each
#' candidate's first-round support, from the project's poll measurement model.
#'
#' @inheritParams fr_polls
#' @return A data frame: `date`, `candidate_id`, `mean`, `sd`, `q05`, `q95`.
#' @export
fr_poll_average <- function(candidate = NULL, since = NULL, until = NULL) {
  x <- .fr_read("polls_average", c("date", "fitted_on"))
  if (!is.null(candidate)) x <- x[.fr_match(x$candidate_id, .fr_ids(candidate)), ]
  if (!is.null(since)) x <- x[x$date >= as.Date(since), ]
  if (!is.null(until)) x <- x[x$date <= as.Date(until), ]
  x[order(x$date, x$candidate_id), ]
}

#' Latest forecast
#'
#' One row per candidate, target and source for the most recent forecast date.
#'
#' @param target One or more of `"share"` (first-round vote share, %), `"first"`
#'   (probability of finishing first), `"qualify"` (probability of reaching the
#'   run-off) and `"win"` (probability of being elected).
#' @param source One or more of `"polls"`, `"markets"`, `"pool"`. Market-based
#'   rows are model-derived beliefs, never raw prices.
#' @inheritParams fr_polls
#' @return A data frame with `value` and, when available, `sd` and quantiles.
#' @export
fr_forecast <- function(target = NULL, source = NULL, candidate = NULL) {
  x <- .fr_read("forecast_latest", c("forecast_date", "as_of"))
  if (!is.null(target)) x <- x[x$target %in% match.arg(target, c("share", "first", "qualify", "win"), several.ok = TRUE), ]
  if (!is.null(source)) x <- x[x$source %in% match.arg(source, c("polls", "markets", "pool"), several.ok = TRUE), ]
  if (!is.null(candidate)) x <- x[.fr_match(x$candidate_id, .fr_ids(candidate)), ]
  x$sha256 <- NULL
  x[order(x$target, x$source, -x$value), ]
}

#' Forecast history
#'
#' Daily first-round share and the probabilities of finishing first, reaching
#' the run-off and winning, since October 2025.
#'
#' @inheritParams fr_poll_average
#' @return A data frame.
#' @export
fr_forecast_history <- function(candidate = NULL, since = NULL, until = NULL) {
  x <- .fr_read("forecast_evolution", "date")
  if (!is.null(candidate)) x <- x[.fr_match(x$candidate_id, .fr_ids(candidate)), ]
  if (!is.null(since)) x <- x[x$date >= as.Date(since), ]
  if (!is.null(until)) x <- x[x$date <= as.Date(until), ]
  x[order(x$date, x$candidate_id), ]
}

#' Run-off pairings
#'
#' Probability that each pairing reaches the run-off and the probability that
#' each side wins it, on the latest date.
#'
#' @param polled If `TRUE`, keep only pairings that have been polled; the
#'   others rest on the model's hierarchical prior and are much less certain.
#' @return A data frame: `pairing_id`, `candidate_a`, `candidate_b`,
#'   `p_pairing`, `p_a_wins`, `p_b_wins`, `polled`.
#' @export
fr_runoff <- function(polled = FALSE) {
  x <- .fr_read("runoff_scenarios", "date")
  x <- x[x$date == max(x$date), ]
  if (polled) x <- x[as.logical(x$polled), ]
  x[order(-x$p_pairing), ]
}

#' Event calendar
#'
#' Dated shocks (candidacies, nominations, dissolutions, ...) with a source each.
#' @return A data frame.
#' @export
fr_events <- function() .fr_read("events", "event_date")

#' Sources, licences and attribution
#'
#' @return A data frame: one row per upstream source with its licence, URL and
#'   last observation, as recorded in the project's metadata. Cite accordingly.
#' @export
fr_sources <- function() {
  f <- file.path(fr_data_dir(), "metadata.json")
  if (!file.exists(f)) stop("No local data. Run fr_update() first.", call. = FALSE)
  m <- jsonlite::fromJSON(f)
  s <- m$sources
  s[, intersect(c("id", "name", "licence", "url", "last_observation", "published"), names(s)), drop = FALSE]
}
