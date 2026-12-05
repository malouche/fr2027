#' A quick tour of the package
#'
#' Shows the main features one after the other: the
#' race at a glance, a comparison of candidates, charts, and a scenario. Each
#' step prints the line of code it runs, so you can reuse it on the real data.
#'
#' If the real data are already on your computer ([fr_update()]), the tour uses
#' them, so you see the real candidates. Otherwise it runs on a temporary copy
#' of the fictional demo data. Either way, your data and the folder they are
#' kept in ([fr_data_dir()]) are left exactly as they were.
#'
#' @param pause Wait for Enter between steps (type `q` to stop). `TRUE` in an
#'   interactive session.
#' @param lang `"fr"` or `"en"` for this tour only; `NULL` uses the current
#'   language ([fr_language()]).
#' @return Nothing (called for what it shows).
#' @examples
#' fr_tour(pause = FALSE)
#' fr_tour(pause = FALSE, lang = "fr")
#' @export
fr_tour <- function(pause = interactive(), lang = NULL) {
  if (!is.null(lang)) {
    old_lang <- fr_language(lang)
    on.exit(fr_language(old_lang), add = TRUE)
  }
  # real data already on the computer are used as they are (read only);
  # otherwise the tour runs on a temporary copy of the fictional demo
  real <- file.exists(file.path(fr_data_dir(), "manifest.json")) && !.fr_is_demo()
  if (!real) {
    tmp <- tempfile("fr2027_tour_")
    old <- options(fr2027.cache = tmp)
    on.exit({ options(old); unlink(tmp, recursive = TRUE) }, add = TRUE)
    fr_update(fr_demo(), quiet = TRUE)
  }
  ids <- .fr_tour_candidates()

  steps <- list(
    list("tour_snapshot", quote(fr_snapshot())),
    list("tour_compare", bquote(fr_compare(.(ids[1:2])))),
    list("tour_forecast", quote(fr_plot_forecast("win"))),
    list("tour_polls", bquote(fr_plot_polls(.(ids[1:3])))),
    list("tour_scenario", bquote(fr_scenario(drop = .(ids[3])))),
    list("tour_scenario_plot", bquote(plot(fr_scenario(drop = .(ids[3])))))
  )
  cat(.tr(if (real) "tour_intro_real" else "tour_intro"), "\n", sep = "")
  for (i in seq_along(steps)) {
    if (pause) {
      a <- readline(.tr("tour_next"))
      if (tolower(trimws(a)) == "q") return(invisible())
    }
    cat("\n", strrep("=", 70), "\n", .tr("tour_step", i, length(steps), .tr(steps[[i]][[1]])), "\n",
        "> ", deparse(steps[[i]][[2]]), "\n\n", sep = "")
    res <- suppressWarnings(eval(steps[[i]][[2]]))
    print(res)
  }
  cat("\n", strrep("=", 70), "\n", .tr("tour_end"), "\n", sep = "")
  invisible()
}

# three candidates for the tour: the leaders of the forecast, by first-round share
.fr_tour_candidates <- function() {
  fw <- .fr_forecast_wide()
  fw$candidate_id[order(-fw$share)][1:3]
}
