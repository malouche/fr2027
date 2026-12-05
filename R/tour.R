#' A quick tour of the package
#'
#' Shows the main features one after the other on the fictional demo data: the
#' race at a glance, a comparison of candidates, charts, and a scenario. Each
#' step prints the line of code it runs, so you can reuse it on the real data.
#'
#' The tour works on a temporary copy of the demo data: your own data, and the
#' folder they are kept in ([fr_data_dir()]), are left exactly as they were.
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
  tmp <- tempfile("fr2027_tour_")
  old <- options(fr2027.cache = tmp)
  on.exit({ options(old); unlink(tmp, recursive = TRUE) }, add = TRUE)
  fr_update(fr_demo(), quiet = TRUE)

  steps <- list(
    list("tour_snapshot", quote(fr_snapshot())),
    list("tour_compare", quote(fr_compare(c("A", "B")))),
    list("tour_forecast", quote(fr_plot_forecast("win"))),
    list("tour_polls", quote(fr_plot_polls(c("A", "B", "C")))),
    list("tour_scenario", quote(fr_scenario(drop = "C"))),
    list("tour_scenario_plot", quote(plot(fr_scenario(drop = "C"))))
  )
  cat(.tr("tour_intro"), "\n", sep = "")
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
