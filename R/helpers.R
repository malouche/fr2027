# Shared helpers: candidate names, demo detection, election dates, chart theme.

.fr_first_round <- as.Date("2027-04-18")
.fr_runoff_day <- as.Date("2027-05-02")

# lower case, no accents, letters and digits only: "Édouard Philippe" -> "edouardphilippe"
.fr_norm <- function(s) {
  s <- tolower(enc2utf8(as.character(s)))
  s <- gsub("\u0153", "oe", s, fixed = TRUE)
  s <- gsub("\u00e6", "ae", s, fixed = TRUE)
  s <- chartr("\u00e0\u00e2\u00e4\u00e1\u00e3\u00e5\u00e7\u00e9\u00e8\u00ea\u00eb\u00ed\u00ec\u00ee\u00ef\u00f1\u00f3\u00f2\u00f4\u00f6\u00f5\u00fa\u00f9\u00fb\u00fc\u00fd\u00ff",
              "aaaaaaceeeeiiiinooooouuuuyy", s)
  gsub("[^a-z0-9]", "", s)
}

# Turn what the user typed (identifier, full name, short name, unambiguous part of
# a name; any case, with or without accents) into candidate identifiers.
.fr_ids <- function(x, cand = NULL) {
  if (is.null(x)) return(NULL)
  x <- as.character(x)
  cand <- cand %||% fr_candidates()
  keys <- data.frame(id = cand$candidate_id, a = .fr_norm(cand$candidate_id),
                     b = .fr_norm(cand$name), c = .fr_norm(cand$short_name), stringsAsFactors = FALSE)
  one <- function(v) {
    n <- .fr_norm(v)
    if (!nzchar(n)) stop("Empty candidate name.", call. = FALSE)
    hit <- keys$id[keys$a == n | keys$b == n | keys$c == n]
    if (length(hit) == 1) return(hit)
    hit <- keys$id[grepl(n, keys$b, fixed = TRUE) | grepl(n, keys$c, fixed = TRUE) | grepl(n, keys$a, fixed = TRUE)]
    if (length(hit) == 1) return(hit)
    if (length(hit) > 1) {
      stop("\"", v, "\" matches several candidates: ",
           paste0(hit, " (", cand$name[match(hit, cand$candidate_id)], ")", collapse = ", "),
           ". Be more precise.", call. = FALSE)
    }
    stop("Unknown candidate: \"", v, "\". See fr_candidates() for the names and identifiers.", call. = FALSE)
  }
  unname(vapply(x, one, character(1)))
}

# display names: short name ("Le Pen") or full name, by identifier
.fr_label <- function(ids, full = FALSE) {
  cd <- tryCatch(fr_candidates(), error = function(e) NULL)
  if (is.null(cd)) return(ids)
  lab <- if (full) cd$name else ifelse(is.na(cd$short_name) | !nzchar(cd$short_name), cd$name, cd$short_name)
  out <- lab[match(ids, cd$candidate_id)]
  out[ids == "other"] <- if (.fr_lang() == "fr") "autres" else "others"
  ifelse(is.na(out), ids, out)
}

.fr_palette <- c("#0072B2", "#E69F00", "#009E73", "#D55E00", "#CC79A7", "#56B4E9",
                 "#F0E442", "#999999", "#882255", "#44AA99", "#117733", "#332288")

# named colours by identifier, from the candidate table, with a fallback palette
.fr_colours <- function(ids) {
  cd <- tryCatch(fr_candidates(), error = function(e) NULL)
  col <- if (is.null(cd)) rep(NA_character_, length(ids)) else cd$colour[match(ids, cd$candidate_id)]
  miss <- is.na(col) | !nzchar(col)
  col[miss] <- rep_len(.fr_palette, sum(miss))
  stats::setNames(col, ids)
}

# Are the cached data the synthetic demo? (metadata says so, or the manifest's source is fr_demo())
.fr_is_demo <- function() {
  f <- file.path(fr_data_dir(), "metadata.json")
  if (file.exists(f)) {
    m <- tryCatch(jsonlite::fromJSON(f), error = function(e) list())
    if (isTRUE(m$synthetic)) return(TRUE)
  }
  FALSE
}

.fr_as_of <- function() {
  f <- file.path(fr_data_dir(), "manifest.json")
  if (file.exists(f)) as.Date(jsonlite::fromJSON(f)$as_of) else NA
}

# the main line-up of the forecast table (the dashboard's "core")
.fr_lineup <- function(x) {
  if ("core" %in% x$lineup) return("core")
  tab <- table(x$lineup[nzchar(x$lineup)])
  if (length(tab)) names(tab)[which.max(tab)] else x$lineup[1]
}

# latest polls-model forecast, one line-up, wide: one row per candidate
.fr_forecast_wide <- function(extended = FALSE) {
  all <- fr_forecast(source = "polls")
  wide <- function(x, ids) {
    g <- function(t, col = "value") {
      y <- x[x$target == t, ]
      stats::setNames(y[[col]], y$candidate_id)
    }
    data.frame(candidate_id = ids, share = unname(g("share")[ids]), share_q05 = unname(g("share", "q05")[ids]),
               share_q95 = unname(g("share", "q95")[ids]), p_first = unname(g("first")[ids]),
               p_qualify = unname(g("qualify")[ids]), p_win = unname(g("win")[ids]),
               forecast_date = rep(max(x$forecast_date), length(ids)), stringsAsFactors = FALSE)
  }
  x <- all[all$lineup == .fr_lineup(all), ]
  out <- wide(x, unique(x$candidate_id[x$target == "share"]))
  out$extended <- FALSE
  if (!extended) return(out)
  # a candidate outside the reference line-up is forecast in the line-up that
  # adds them to it ("core+<id>")
  y <- all[all$lineup == paste0("core+", all$candidate_id) & !all$candidate_id %in% out$candidate_id, ]
  if (!nrow(y)) return(out)
  more <- wide(y, unique(y$candidate_id[y$target == "share"]))
  more$extended <- TRUE
  rbind(out, more)
}

# names with a star for the candidates outside the reference line-up, and the
# sentence that explains the star
.fr_star <- function(f) paste0(.fr_label(f$candidate_id), ifelse(f$extended, " *", ""))
.fr_star_note <- function(f) {
  .tr("ext_note", paste(.fr_label(f$candidate_id[f$extended]), collapse = ", "))
}

# caption under every chart: source, licence, as-of date, demo warning
.fr_caption <- function(source = .tr("caption_src")) {
  as_of <- .fr_as_of()
  parts <- c(source, if (!is.na(as_of)) .tr("data_as_of", .fmt_date(as_of)))
  cap <- paste(parts, collapse = " ")
  if (.fr_is_demo()) cap <- paste0(toupper(.tr("demo_short")), ". ", cap)
  paste(strwrap(cap, 110), collapse = "\n")
}

.fr_theme <- function() {
  ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(plot.title = ggplot2::element_text(face = "bold"),
                   plot.title.position = "plot", plot.caption.position = "plot",
                   plot.caption = ggplot2::element_text(colour = "grey40", size = 8, hjust = 0),
                   plot.subtitle = ggplot2::element_text(colour = "grey30"),
                   panel.grid.minor = ggplot2::element_blank(),
                   legend.position = "bottom", legend.title = ggplot2::element_blank())
}

.lab_pct <- function(x) .fmt_pct(x, 0)
.lab_prob <- function(x) .fmt_prob(x)

.fr_rule <- function(title) {
  cat("\n", title, "\n", strrep("-", min(nchar(title), 78)), "\n", sep = "")
}

# print a data frame with left-aligned text columns, no row names
.fr_print_table <- function(df) {
  df[] <- lapply(df, as.character)
  w <- pmax(nchar(names(df)), vapply(df, function(v) max(nchar(v), 0L), integer(1)))
  pad <- function(v) paste0(v, strrep(" ", pmax(w - nchar(v), 0)))   # nchar counts characters, not bytes
  line <- function(v) paste0("  ", paste(pad(v), collapse = "  "))
  cat(line(names(df)), "\n", sep = "")
  for (i in seq_len(nrow(df))) cat(line(unlist(df[i, ])), "\n", sep = "")
}

.fr_demo_banner <- function() {
  if (.fr_is_demo()) cat("!! ", .tr("demo_banner"), "\n", sep = "")
}

# the first n of `ranked` (identifiers, best first), plus the candidate whose
# poll average rose most over the last `days`, if it is not already among them
.fr_leading <- function(ranked, n, pa = fr_poll_average(), days = 30) {
  top <- utils::head(ranked, n)
  last <- pa[pa$date == max(pa$date), ]
  then <- pa[pa$date == max(pa$date) - days, ]
  rise <- last$mean - then$mean[match(last$candidate_id, then$candidate_id)]
  if (any(rise > 0, na.rm = TRUE)) union(top, intersect(last$candidate_id[which.max(rise)], ranked)) else top
}

