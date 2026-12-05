#' Save results as CSV files, with the credit line the licence requires
#'
#' Writes a data frame, or every table of a comparison, scenario or snapshot,
#' to CSV, and next to it a short text file (`..._README.txt`, or
#' `..._LISEZMOI.txt` in French) that says where the data come from, their date
#' and their licence. The data are licensed CC BY-SA 4.0: if you republish them,
#' or a table made from them, keep that credit and that licence.
#'
#' @param x A data frame (for example from [fr_polls()] or [fr_forecast()]), or
#'   the result of [fr_compare()], [fr_scenario()] or [fr_snapshot()].
#' @param file Path of the CSV file. For a result made of several tables, one
#'   file per table is written, named `<file>_<table>.csv`.
#' @param excel If `TRUE`, write the format a French Excel opens directly:
#'   semicolon separator, decimal comma, UTF-8 with a byte-order mark.
#' @return Invisibly, the paths of the files written.
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo(), quiet = TRUE)     # fictional demo data
#' f <- file.path(tempdir(), "forecast.csv")
#' fr_export(fr_forecast(target = "win", source = "polls"), f)
#' fr_export(fr_compare(c("cand_a", "cand_b")), file.path(tempdir(), "a_vs_b.csv"), excel = TRUE)
#' options(old)
#' @export
fr_export <- function(x, file, excel = FALSE) {
  if (missing(file) || !nzchar(file)) stop("Give a file name, for example \"results.csv\".", call. = FALSE)
  tabs <- if (is.data.frame(x)) {
    list(x)
  } else if (inherits(x, "fr_compare")) {
    x[c("today", "polls", "forecast", "head_to_head", "runoff")]
  } else if (inherits(x, "fr_scenario")) {
    x[c("summary", "pairings")]
  } else if (inherits(x, "fr_snapshot")) {
    list(forecast = x$forecast, runoff = x$runoff, moves = x$moves)
  } else {
    stop("`x` must be a data frame or a result of fr_compare(), fr_scenario() or fr_snapshot().", call. = FALSE)
  }
  stem <- sub("\\.csv$", "", file, ignore.case = TRUE)
  paths <- if (length(tabs) == 1) paste0(stem, ".csv") else paste0(stem, "_", names(tabs), ".csv")
  dir.create(dirname(stem), recursive = TRUE, showWarnings = FALSE)
  for (i in seq_along(tabs)) {
    d <- as.data.frame(tabs[[i]])
    if (excel) {
      con <- file(paths[i], open = "wb")
      writeBin(as.raw(c(0xef, 0xbb, 0xbf)), con)
      close(con)
      suppressWarnings(utils::write.table(d, paths[i], sep = ";", dec = ",", row.names = FALSE, qmethod = "double",
                                          fileEncoding = "UTF-8", append = TRUE, na = ""))
    } else {
      utils::write.csv(d, paths[i], row.names = FALSE, fileEncoding = "UTF-8", na = "")
    }
  }
  readme <- paste0(stem, "_", .tr("exp_readme"), ".txt")
  writeLines(enc2utf8(format(fr_cite())), readme, useBytes = TRUE)
  out <- c(paths, readme)
  message(.tr("exp_written", paste(basename(out), collapse = ", ")))
  invisible(out)
}

#' How to cite and credit the data
#'
#' The reference of the data release in your cache, the licence and what it
#' asks of you, the credit line to put under a chart, and the reference of the
#' package, in the language set by [fr_language()].
#'
#' @return An object of class `fr_cite` (a character vector), printed as text.
#'   `format()` gives the lines.
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo(), quiet = TRUE)
#' fr_cite()
#' options(old)
#' @export
fr_cite <- function() {
  as_of <- .fr_as_of()
  yr <- if (is.na(as_of)) format(Sys.Date(), "%Y") else format(as_of, "%Y")
  rel <- if (is.na(as_of)) "?" else format(as_of)
  credit <- if (.fr_lang() == "fr") {
    paste0("Source : projet FR2027 Electoral Climate (D. Malouche), sondages compil\u00e9s par Wikip\u00e9dia, CC BY-SA 4.0",
           if (!is.na(as_of)) paste0(", donn\u00e9es au ", .fmt_date(as_of)), ".")
  } else {
    paste0("Source: FR2027 Electoral Climate project (D. Malouche), polls compiled by Wikipedia, CC BY-SA 4.0",
           if (!is.na(as_of)) paste0(", data as of ", .fmt_date(as_of)), ".")
  }
  txt <- c(.tr("cite_title"), "",
           if (.fr_is_demo()) c(paste("!!", .tr("cite_demo")), ""),
           .tr("cite_project", yr, rel), "",
           .tr("cite_polls"), "",
           .tr("cite_licence"), "",
           .tr("cite_chart", credit), "",
           .tr("cite_law"), "",
           .tr("cite_package"))
  structure(txt, class = "fr_cite")
}

#' @export
format.fr_cite <- function(x, width = 90, ...) {
  unlist(lapply(unclass(x), function(l) if (nzchar(l)) strwrap(l, width) else ""))
}

#' @export
print.fr_cite <- function(x, ...) {
  cat(format(x), sep = "\n")
  invisible(x)
}
