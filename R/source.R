#' @keywords internal
#' @importFrom ggplot2 .data
"_PACKAGE"

# Tables the package knows about. `.fr_required` must all be present in a source;
# the simulation sample is optional (without it fr_scenario() is unavailable).
.fr_required <- c(
  "candidates.csv", "polls_observed.csv", "polls_average.csv",
  "forecast_latest.csv", "forecast_evolution.csv",
  "runoff_scenarios.csv", "runoff_share.csv", "events.csv", "metadata.json"
)
.fr_optional <- c("simulation_sample.csv", "sample_meta.json",
                  "pollster_house.csv", "pollster_agreement.csv", "pollster_dispersion.csv",
                  "pollster_latest.csv", "dynamics_speed.csv", "dynamics_chances.csv",
                  "dynamics_switch.csv", "changes.csv", "attention.csv")

#' Where the local copy of the data is kept
#'
#' By default the data go to R's standard folder for package data on your
#' computer (`tools::R_user_dir("fr2027", "cache")`), so you do not have to
#' think about it. To keep them somewhere you choose, for example next to your
#' project or in a folder you back up, give a path: it is used for the rest of
#' the session, and [fr_update()] then downloads into it.
#'
#' To use that folder every time, put `options(fr2027.cache = "your/folder")`
#' in your `.Rprofile` (open it with `usethis::edit_r_profile()`).
#'
#' @param path `NULL` (the default) returns the folder in use. A path sets it
#'   for the session; the folder is created if needed.
#' @return The folder in use (character); when `path` is given, the previous
#'   one, invisibly.
#' @examples
#' fr_data_dir()                                  # where the data are now
#' old <- options("fr2027.cache")                 # remember the current setting
#' fr_data_dir(file.path(tempdir(), "fr2027-data"))
#' fr_update(fr_demo(), quiet = TRUE)
#' list.files(fr_data_dir())
#' options(old)                                   # back to the previous folder
#' @export
fr_data_dir <- function(path = NULL) {
  current <- getOption("fr2027.cache", tools::R_user_dir("fr2027", which = "cache"))
  if (is.null(path)) return(current)
  path <- path.expand(as.character(path)[1])
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  if (!dir.exists(path)) stop("Cannot create the folder: ", path, call. = FALSE)
  options(fr2027.cache = normalizePath(path, winslash = "/"))
  invisible(current)
}

# The project's public data releases (https://github.com/malouche/fr2027-data):
# `latest` always points at the most recent release.
.fr_default_source <- "https://github.com/malouche/fr2027-data/releases/latest/download"
.fr_pkgsite <- "https://malouche.github.io/fr2027/"
.fr_guide <- c(en = "https://malouche.github.io/fr2027/articles/fr2027.html",
               fr = "https://malouche.github.io/fr2027/articles/fr2027-fr.html")
.fr_site <- "https://fr2027-electoral-climate.netlify.app/"
.fr_releases_page <- "https://github.com/malouche/fr2027-data/releases"

# The data are released every Monday: the first Monday after the release in the
# cache, or after today if that one has already gone by without a new release.
.fr_next_release <- function(as_of, today = Sys.Date()) {
  wd <- function(d) as.integer(format(d, "%u"))        # 1 = Monday
  d <- as.Date(as_of); d <- d + (8L - wd(d))           # Monday after the release
  if (d < today) d <- today + (8L - wd(today)) %% 7L   # already past: next Monday on or after today
  d
}

#' Resolve the data source
#'
#' A source is either a folder (for example the `dashboard/data` folder of the
#' project repository) or the base URL of a web location that serves the same
#' files. Resolution order: the `source` argument, `options(fr2027.source)`,
#' the `FR2027_SOURCE` environment variable, then the latest release of the
#' project's data repository.
#' @noRd
fr_source <- function(source = NULL) {
  source %||% getOption("fr2027.source") %||% {
    e <- Sys.getenv("FR2027_SOURCE", unset = ""); if (nzchar(e)) e else NULL
  } %||% .fr_default_source
}

`%||%` <- function(a, b) if (is.null(a)) b else a

#' Synthetic demo data shipped with the package
#'
#' The path of a folder of synthetic tables with the same layout as the real
#' export: fictional candidates (`cand_a` to `cand_k`), pollsters and events.
#' Use it to try the package, run the examples and build the vignette without
#' the real data. Nothing in it is a real poll or forecast.
#'
#' @return A path (character), to pass to [fr_update()].
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_demo_"))
#' fr_update(fr_demo())
#' fr_info()
#' options(old)
#' @export
fr_demo <- function() {
  system.file("extdata", "demo", package = "fr2027", mustWork = TRUE)
}

#' Download (or copy) the latest published tables into the local cache
#'
#' This is the one command that brings everything up to date. It stages every
#' file first and only replaces the cache when all required files arrived, so a
#' failed update never leaves a half-updated cache.
#'
#' The package does not re-run collectors or models: the data are as fresh as
#' the last export of the FR2027 pipeline. See [fr_info()] for the as-of date.
#'
#' By default the tables come from the latest release of the project's data
#' repository, <https://github.com/malouche/fr2027-data/releases>. To keep a
#' fixed version, point `source` at one release:
#' `"https://github.com/malouche/fr2027-data/releases/download/<tag>"`, where
#' the tag is the forecast date.
#'
#' @param source A folder (for example the `dashboard/data` folder of the project
#'   repository) or the base URL of a web location serving the same files. `NULL`
#'   uses `options(fr2027.source)`, then the `FR2027_SOURCE` environment variable,
#'   then the latest release at
#'   `https://github.com/malouche/fr2027-data/releases/latest/download`.
#' @param quiet Suppress the progress message.
#' @return Invisibly, the paths of the files now in the cache.
#' @examples
#' old <- options(fr2027.cache = tempfile("fr2027_"))
#' fr_update(fr_demo())    # the synthetic demo data; fr_update() gets the real data
#' fr_info()
#' options(old)
#' @export
fr_update <- function(source = NULL, quiet = FALSE) {
  source <- fr_source(source)
  is_url <- grepl("^https?://", source)
  if (!is_url && !dir.exists(path.expand(source))) {
    stop("Source folder not found: ", source, call. = FALSE)
  }
  stage <- tempfile("fr2027_stage_"); dir.create(stage)
  on.exit(unlink(stage, recursive = TRUE), add = TRUE)
  fetch <- function(f) {
    dest <- file.path(stage, f)
    ok <- tryCatch({
      if (is_url) {
        suppressWarnings(utils::download.file(paste0(sub("/+$", "", source), "/", f),
                                              dest, quiet = TRUE, mode = "wb")) == 0
      } else {
        file.copy(file.path(path.expand(source), f), dest)
      }
    }, error = function(e) FALSE)
    isTRUE(ok) && file.exists(dest) && file.size(dest) > 0
  }
  got <- vapply(c(.fr_required, .fr_optional), fetch, logical(1))
  lost <- names(got)[!got & names(got) %in% .fr_required]
  if (is_url && !any(got)) {
    stop("Update aborted, the cache was left unchanged. Nothing could be downloaded from ",
         source, ".",
         if (identical(source, .fr_default_source))
           paste0(" Either no data release has been published yet (see ", .fr_releases_page,
                  ") or you are offline.") else " Check the address and your connection.",
         " To try the package meanwhile, run fr_update(fr_demo()).", call. = FALSE)
  }
  if (length(lost)) {
    stop("Update aborted, the cache was left unchanged. Missing from the source: ",
         paste(lost, collapse = ", "), call. = FALSE)
  }
  dir <- fr_data_dir(); dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  had_real <- file.exists(file.path(dir, "manifest.json")) && !.fr_is_demo()
  # an optional file that vanished from the source must not linger in the cache
  unlink(file.path(dir, setdiff(.fr_optional, names(got)[got])))
  files <- names(got)[got]
  file.copy(file.path(stage, files), file.path(dir, files), overwrite = TRUE)
  fl <- utils::read.csv(file.path(dir, "forecast_latest.csv"), stringsAsFactors = FALSE)
  manifest <- list(source = source, retrieved_at = format(Sys.time(), "%Y-%m-%dT%H:%M:%S%z"),
                   as_of = max(fl$forecast_date), files = files,
                   scenarios = "simulation_sample.csv" %in% files)
  writeLines(jsonlite::toJSON(manifest, auto_unbox = TRUE, pretty = TRUE),
             file.path(dir, "manifest.json"))
  if (!quiet) {
    demo <- .fr_is_demo()
    msg <- if (demo) .tr("upd_demo", .fmt_date(manifest$as_of)) else
      .tr("upd_real", length(files), .fmt_date(manifest$as_of))
    if (had_real && demo) msg <- paste0(msg, "\n", .tr("upd_replaced"))
    message(msg, if (!manifest$scenarios) .tr("upd_nosample"))
    if (!demo) message(.tr("upd_next", .fmt_date(.fr_next_release(manifest$as_of))))
    if (!demo) {
      pd <- utils::packageDescription("fr2027", fields = c("Version", "Date"))
      message(.tr("upd_pkg", pd$Version, if (is.na(pd$Date)) "-" else .fmt_date(pd$Date), .fr_site))
      message(.tr("upd_guide", .fr_guide[[.fr_lang()]], .fr_pkgsite))
    }
    message(.tr("upd_where", dir))
    if (!demo) message(.tr("upd_tip_dir"), "\n", .tr("upd_tip_lang"), "\n\n", .tr("upd_examples"))
  }
  invisible(file.path(dir, files))
}

#' What is in the local cache
#'
#' @return A list with `source`, `retrieved_at`, `as_of`, `age_days` (days
#'   between `as_of` and today) and `scenarios` (is the simulation sample
#'   available?), printed in a readable form. `NULL` if the cache is empty.
#' @export
fr_info <- function() {
  f <- file.path(fr_data_dir(), "manifest.json")
  if (!file.exists(f)) {
    message("fr2027: empty cache. Run fr_update().")
    return(invisible(NULL))
  }
  m <- jsonlite::fromJSON(f)
  m$age_days <- as.integer(Sys.Date() - as.Date(m$as_of))
  structure(m, class = "fr_info")
}

#' @export
print.fr_info <- function(x, ...) {
  .fr_demo_banner()
  src <- if (.fr_is_demo()) .tr("demo_short") else x$source
  out <- data.frame(c(.tr("info_source"), .tr("info_asof"), .tr("info_retrieved"), .tr("info_folder"), .tr("info_scen")),
                    c(src, .tr("info_age", .fmt_date(x$as_of), x$age_days), x$retrieved_at, fr_data_dir(),
                      if (isTRUE(x$scenarios)) .tr("info_yes") else .tr("info_no")))
  names(out) <- c("fr2027", "")
  .fr_print_table(out)
  invisible(x)
}

.fr_read <- function(name, dates = character()) {
  f <- file.path(fr_data_dir(), paste0(name, ".csv"))
  if (!file.exists(f)) {
    stop("No local data for '", name, "'. Run fr_update() first.", call. = FALSE)
  }
  x <- utils::read.csv(f, stringsAsFactors = FALSE, check.names = FALSE)
  for (d in intersect(dates, names(x))) x[[d]] <- as.Date(x[[d]])
  x
}

.fr_match <- function(x, ids, what = "candidate") {
  bad <- setdiff(ids, unique(x))
  if (length(bad)) {
    stop("Unknown ", what, ": ", paste(bad, collapse = ", "),
         ". See fr_candidates() for the identifiers.", call. = FALSE)
  }
  x %in% ids
}
