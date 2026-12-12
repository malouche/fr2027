#' Choose the language of the package: French or English
#'
#' Printed results, chart titles and labels, and messages follow this setting.
#' The data frames the functions return keep the same column names in both
#' languages, so code written in one language runs in the other.
#'
#' Without a call, the language comes from `options(fr2027.lang)`, then the
#' `FR2027_LANG` environment variable, then the language of your R session
#' (French if it starts with `fr`), and English otherwise.
#'
#' @param lang `"fr"` (français) or `"en"` (English). `NULL` returns the
#'   current language without changing it.
#' @return The current language code (`"fr"` or `"en"`); when `lang` is given,
#'   the previous one, invisibly.
#' @examples
#' old <- fr_language("fr")
#' fr_language()
#' fr_language(old)
#' @export
fr_language <- function(lang = NULL) {
  if (is.null(lang)) return(.fr_lang())
  lang <- tolower(substr(as.character(lang)[1], 1, 2))
  if (!lang %in% c("fr", "en")) stop("`lang` must be \"fr\" or \"en\".", call. = FALSE)
  old <- .fr_lang()
  options(fr2027.lang = lang)
  invisible(old)
}

.fr_lang <- function() {
  l <- getOption("fr2027.lang")
  if (is.null(l)) {
    e <- Sys.getenv("FR2027_LANG", unset = "")
    if (nzchar(e)) l <- e
  }
  if (is.null(l)) {
    loc <- c(Sys.getenv("LANGUAGE"), Sys.getenv("LC_ALL"), Sys.getenv("LC_MESSAGES"), Sys.getenv("LANG"),
             tryCatch(Sys.getlocale("LC_MESSAGES"), error = function(e) ""))
    loc <- loc[nzchar(loc) & !loc %in% c("C", "POSIX")]
    l <- if (length(loc) && grepl("^fr", tolower(loc[1]))) "fr" else "en"
  }
  l <- tolower(substr(l, 1, 2))
  if (l %in% c("fr", "en")) l else "en"
}

# Translate a key, then fill %s / %d placeholders with sprintf().
.tr <- function(key, ...) {
  s <- .fr_dict[[key]]
  if (is.null(s)) stop("internal: no text for key '", key, "'", call. = FALSE)
  sprintf(s[[.fr_lang()]], ...)   # every literal % in the texts is written %%
}

# ---- number and date formatting (no dependence on the system locale) -------

.nbsp <- "\u00a0"

.fmt_num <- function(x, digits = 1) {
  out <- formatC(round(x, digits), format = "f", digits = digits)
  if (.fr_lang() == "fr") out <- sub(".", ",", out, fixed = TRUE)
  out[is.na(x)] <- "-"
  out
}

# shares already in percent (25.6 -> "25.6%" / "25,6 %")
.fmt_pct <- function(x, digits = 1) {
  out <- paste0(.fmt_num(x, digits), if (.fr_lang() == "fr") paste0(.nbsp, "%") else "%")
  out[is.na(x)] <- "-"
  out
}

# probabilities in [0, 1] -> "62%"; tiny and near-certain values are not shown as 0 or 100
.fmt_prob <- function(p) {
  pct <- 100 * p
  out <- ifelse(pct < 1 & pct > 0, "<1", ifelse(pct > 99 & pct < 100, ">99", .fmt_num(pct, 0)))
  out <- paste0(out, if (.fr_lang() == "fr") paste0(.nbsp, "%") else "%")
  out[is.na(p)] <- "-"
  out
}

# signed change in points: "+1.2" / "-0.8"
.fmt_pts <- function(x, digits = 1) {
  x <- round(x, digits) + 0                  # + 0 turns -0 into 0, so no "-0" or "+0"
  out <- paste0(ifelse(x > 0, "+", ""), .fmt_num(x, digits))
  out[is.na(x)] <- "-"
  out
}

.fmt_interval <- function(lo, hi, digits = 1) {
  paste0(.fmt_num(lo, digits), if (.fr_lang() == "fr") " \u00e0 " else " to ", .fmt_num(hi, digits))
}

.months <- list(
  en = c("January", "February", "March", "April", "May", "June", "July", "August",
         "September", "October", "November", "December"),
  fr = c("janvier", "f\u00e9vrier", "mars", "avril", "mai", "juin", "juillet", "ao\u00fbt",
         "septembre", "octobre", "novembre", "d\u00e9cembre"),
  en_short = c("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"),
  fr_short = c("janv.", "f\u00e9vr.", "mars", "avr.", "mai", "juin", "juil.", "ao\u00fbt",
               "sept.", "oct.", "nov.", "d\u00e9c.")
)

# "30 November 2026" / "30 novembre 2026"
.fmt_date <- function(d) {
  d <- as.Date(d)
  lt <- as.POSIXlt(d)
  m <- .months[[.fr_lang()]][lt$mon + 1]
  out <- paste(lt$mday, m, lt$year + 1900)
  out[is.na(d)] <- "-"
  out
}

# axis labels: "Nov 2026" / "nov. 2026"
.fmt_month <- function(d) {
  lt <- as.POSIXlt(as.Date(d))
  out <- paste(.months[[paste0(.fr_lang(), "_short")]][lt$mon + 1], lt$year + 1900)
  out[is.na(d)] <- ""
  out
}

# ---- the texts -------------------------------------------------------------
# Every key has an English and a French version. Keep the placeholders (%s, %d)
# in the same order in both.

.fr_dict <- list(
  lang_set = c(en = "fr2027: language set to English.", fr = "fr2027 : langue r\u00e9gl\u00e9e sur le fran\u00e7ais."),
  demo_banner = c(en = "DEMO DATA: fictional candidates and polls, not real results.",
                  fr = "DONN\u00c9ES DE D\u00c9MONSTRATION : candidats et sondages fictifs, pas de vrais r\u00e9sultats."),
  demo_short = c(en = "Fictional demo data", fr = "Donn\u00e9es fictives (d\u00e9mo)"),
  data_as_of = c(en = "Data as of %s", fr = "Donn\u00e9es au %s"),
  caption_src = c(en = "Source: FR2027 Electoral Climate project (D. Malouche), from published polls (Wikipedia, CC BY-SA 4.0).",
                  fr = "Source : projet FR2027 Electoral Climate (D. Malouche), d'apr\u00e8s les sondages publi\u00e9s (Wikip\u00e9dia, CC BY-SA 4.0)."),
  modelled = c(en = "Model estimates, not certainties.", fr = "Estimations d'un mod\u00e8le, pas des certitudes."),
  # update and info
  upd_demo = c(en = "fr2027: fictional demo data loaded (candidates A to K, not real results; as of %s). For a quick tour of the package: fr_tour(). For the real data: fr_update().",
               fr = "fr2027 : donn\u00e9es fictives de d\u00e9monstration charg\u00e9es (candidats A \u00e0 K, pas de vrais r\u00e9sultats ; au %s). Visite guid\u00e9e du package : fr_tour(). Vraies donn\u00e9es : fr_update()."),
  upd_real = c(en = "fr2027: %d files downloaded. The results in the package are the forecast as of %s (the latest release).",
               fr = "fr2027 : %d fichiers t\u00e9l\u00e9charg\u00e9s. Les r\u00e9sultats du package sont la pr\u00e9vision au %s (derni\u00e8re publication)."),
  upd_pkg = c(en = "Package fr2027 %s (installed version dated %s). Project website: %s",
              fr = "Package fr2027 %s (version install\u00e9e du %s). Site du projet : %s"),
  upd_examples = c(en = paste(
    "Try these, copy and paste them as they are:",
    "  fr_snapshot()                  # the race at a glance",
    "  fr_candidates()                # candidate ids: see the column candidate_id",
    "  fr_compare(c(\"lepen_marine\", \"melenchon_jeanluc\"))   # two candidates side by side",
    "  fr_plot_forecast()             # chart: forecast for election day",
    "  fr_plot_polls(c(\"lepen_marine\", \"melenchon_jeanluc\")) # chart: polls and poll average",
    "  fr_plot_history(\"win\")        # chart: chances of winning over time",
    "  fr_scenario(drop = \"philippe_edouard\")  # what if Philippe does not run?",
    "  fr_info()                      # which data you hold, and since when",
    "  fr_tour()                      # guided tour (fictional demo data)", sep = "\n"),
    fr = paste(
    "\u00c0 essayer, \u00e0 copier-coller tel quel :",
    "  fr_snapshot()                  # la course en un coup d'\u0153il",
    "  fr_candidates()                # identifiants des candidats : colonne candidate_id",
    "  fr_compare(c(\"lepen_marine\", \"melenchon_jeanluc\"))   # deux candidats c\u00f4te \u00e0 c\u00f4te",
    "  fr_plot_forecast()             # graphique : pr\u00e9vision pour le jour du vote",
    "  fr_plot_polls(c(\"lepen_marine\", \"melenchon_jeanluc\")) # graphique : sondages et moyenne",
    "  fr_plot_history(\"win\")        # graphique : chances de victoire dans le temps",
    "  fr_scenario(drop = \"philippe_edouard\")  # et si Philippe ne se pr\u00e9sente pas ?",
    "  fr_info()                      # les donn\u00e9es que vous avez, et depuis quand",
    "  fr_tour()                      # visite guid\u00e9e (donn\u00e9es fictives)", sep = "\n")),
  upd_guide = c(en = "Step-by-step guide (vignette): %s\nAll functions: %s",
                fr = "Guide pas \u00e0 pas (vignette) : %s\nToutes les fonctions : %s"),
  upd_next = c(en = "Next update: expected on %s (new data are released every Monday). Run fr_update() again then.",
               fr = "Prochaine mise \u00e0 jour : pr\u00e9vue le %s (nouvelles donn\u00e9es chaque lundi). Relancez alors fr_update()."),
  upd_replaced = c(en = "Note: this replaced the real data in your folder; fr_update() brings them back. To try the package without touching your data, use fr_tour().",
                   fr = "Attention : les vraies donn\u00e9es de votre dossier ont \u00e9t\u00e9 remplac\u00e9es ; fr_update() les r\u00e9cup\u00e8re. Pour essayer le package sans toucher \u00e0 vos donn\u00e9es : fr_tour()."),
  upd_nosample = c(en = " No simulation sample, so fr_scenario() is unavailable.",
                   fr = " Pas d'\u00e9chantillon de simulations : fr_scenario() est indisponible."),
  upd_where = c(en = "Stored in: %s",
                fr = "Enregistr\u00e9 dans : %s"),
  upd_tip_dir = c(en = "To keep the data in another folder, run fr_data_dir(\"your/folder\") and then fr_update() again. To use that folder every time, add options(fr2027.cache = \"your/folder\") to your .Rprofile (usethis::edit_r_profile()).",
                  fr = "Pour garder les donn\u00e9es dans un autre dossier : fr_data_dir(\"votre/dossier\") puis relancez fr_update(). Pour l'utiliser \u00e0 chaque session, ajoutez options(fr2027.cache = \"votre/dossier\") \u00e0 votre .Rprofile (usethis::edit_r_profile())."),
  upd_tip_lang = c(en = "To have the package speak French: fr_language(\"fr\") (back to English: fr_language(\"en\")).",
                   fr = "Pour que le package parle anglais : fr_language(\"en\") (retour au fran\u00e7ais : fr_language(\"fr\"))."),
  info_source = c(en = "source", fr = "source"),
  info_asof = c(en = "forecast as of", fr = "pr\u00e9vision au"),
  info_age = c(en = "%s (%d days ago)", fr = "%s (il y a %d jours)"),
  info_retrieved = c(en = "retrieved", fr = "r\u00e9cup\u00e9r\u00e9 le"),
  info_folder = c(en = "folder", fr = "dossier"),
  info_scen = c(en = "scenarios", fr = "sc\u00e9narios"),
  info_yes = c(en = "available", fr = "disponibles"),
  info_no = c(en = "not available", fr = "indisponibles"),
  # tour
  tour_intro = c(en = "A quick tour of fr2027, on fictional demo data (your own data are not touched).",
                 fr = "Visite guid\u00e9e de fr2027, sur des donn\u00e9es fictives (vos propres donn\u00e9es ne sont pas modifi\u00e9es)."),
  tour_intro_real = c(en = "A quick tour of fr2027, on the real data in your folder (nothing is changed).",
                      fr = "Visite guid\u00e9e de fr2027, sur les vraies donn\u00e9es de votre dossier (rien n'est modifi\u00e9)."),
  tour_next = c(en = "Press Enter for the next step (q to stop) ", fr = "Entr\u00e9e pour l'\u00e9tape suivante (q pour arr\u00eater) "),
  tour_step = c(en = "Step %d of %d: %s", fr = "\u00c9tape %d sur %d : %s"),
  tour_snapshot = c(en = "the race at a glance", fr = "la course en bref"),
  tour_compare = c(en = "compare the two leading candidates (names, short names or identifiers all work)",
                   fr = "comparer les deux candidats en t\u00eate (noms, noms courts ou identifiants)"),
  tour_forecast = c(en = "a chart ready to publish: the chance of being elected",
                    fr = "un graphique pr\u00eat \u00e0 publier : la probabilit\u00e9 d'\u00eatre \u00e9lu"),
  tour_polls = c(en = "the polls and their average", fr = "les sondages et leur moyenne"),
  tour_scenario = c(en = "a scenario: what if the third candidate did not run?", fr = "un sc\u00e9nario : et si le troisi\u00e8me candidat ne se pr\u00e9sentait pas ?"),
  tour_scenario_plot = c(en = "the same scenario as a chart", fr = "le m\u00eame sc\u00e9nario en graphique"),
  tour_end = c(en = paste("That's the tour. Next:",
                          "  fr_update()                     get the real data",
                          "  fr_language(\"fr\")               switch to French",
                          "  fr_export(x, \"file.csv\")        save a result, with the credit note",
                          "  fr_cite()                       how to cite the data",
                          "  vignette(\"fr2027\")              the full guide", sep = "\n"),
               fr = paste("Fin de la visite. Ensuite :",
                          "  fr_update()                     r\u00e9cup\u00e9rer les vraies donn\u00e9es",
                          "  fr_language(\"en\")               passer \u00e0 l'anglais",
                          "  fr_export(x, \"fichier.csv\")     enregistrer un r\u00e9sultat, avec la mention des sources",
                          "  fr_cite()                       comment citer les donn\u00e9es",
                          "  vignette(\"fr2027-fr\")           le guide complet en fran\u00e7ais", sep = "\n")),
  # snapshot
  snap_title = c(en = "The 2027 presidential election at a glance", fr = "La pr\u00e9sidentielle 2027 en bref"),
  snap_dates = c(en = "First round %s (in %d days), run-off %s.", fr = "Premier tour le %s (dans %d jours), second tour le %s."),
  snap_forecast = c(en = "Forecast for election day, according to the polls (90%% interval):",
                    fr = "Pr\u00e9vision pour le jour du vote, selon les sondages (intervalle \u00e0 90 %%) :"),
  snap_runoff = c(en = "Most likely run-off: %s vs %s (probability %s). If it happens, %s is favoured (%s).",
                  fr = "Second tour le plus probable : %s contre %s (probabilit\u00e9 %s). Dans ce cas, %s est favori (%s)."),
  snap_moves = c(en = "Poll average, change over the last %d days:", fr = "Moyenne des sondages, variation sur les %d derniers jours :"),
  snap_up = c(en = "  up:   %s", fr = "  en hausse : %s"),
  snap_down = c(en = "  down: %s", fr = "  en baisse : %s"),
  snap_none = c(en = "none of 1 point or more", fr = "aucune d'au moins 1 point"),
  snap_polls = c(en = "%d poll(s) by %d institute(s) in the last %d days (latest: %s).",
                 fr = "%d sondage(s) de %d institut(s) sur les %d derniers jours (dernier : %s)."),
  snap_nopolls = c(en = "No poll in the last %d days.", fr = "Aucun sondage sur les %d derniers jours."),
  snap_more = c(en = "More: fr_compare(), fr_plot_forecast(), fr_scenario(). Language: fr_language(\"fr\").",
                fr = "Pour aller plus loin : fr_compare(), fr_plot_forecast(), fr_scenario(). Langue : fr_language(\"en\")."),
  # column headers of printed tables
  h_candidate = c(en = "candidate", fr = "candidat"),
  h_share = c(en = "first round", fr = "1er tour"),
  h_interval = c(en = "90%% interval", fr = "intervalle 90 %%"),
  h_first = c(en = "first", fr = "en t\u00eate"),
  h_qualify = c(en = "run-off", fr = "qualifi\u00e9"),
  h_win = c(en = "elected", fr = "\u00e9lu"),
  h_avg = c(en = "poll average", fr = "moyenne"),
  h_change = c(en = "change", fr = "variation"),
  h_polls = c(en = "polls", fr = "sondages"),
  h_range = c(en = "min-max", fr = "min-max"),
  h_latest = c(en = "latest poll", fr = "dernier sondage"),
  h_baseline = c(en = "baseline", fr = "r\u00e9f\u00e9rence"),
  h_scenario = c(en = "scenario", fr = "sc\u00e9nario"),
  # compare
  cmp_title = c(en = "Comparing %s", fr = "Comparaison : %s"),
  cmp_and = c(en = " and ", fr = " et "),
  cmp_today = c(en = "Today: poll average on %s (90%% interval), change over %d days",
                fr = "Aujourd'hui : moyenne des sondages au %s (intervalle \u00e0 90 %%), variation sur %d jours"),
  cmp_polls = c(en = "Polls of the last %d days", fr = "Sondages des %d derniers jours"),
  cmp_forecast = c(en = "Election day (18 April 2027), according to the polls",
                   fr = "Jour du vote (18 avril 2027), selon les sondages"),
  cmp_h2h = c(en = "Who finishes ahead in the first round?", fr = "Qui arrive devant au premier tour ?"),
  cmp_h2h_line = c(en = "  %s ahead of %s: %s of simulations; gap %s points (90%%: %s). Gap today: %s.",
                   fr = "  %s devant %s : %s des simulations ; \u00e9cart %s points (90 %% : %s). \u00c9cart aujourd'hui : %s."),
  cmp_h2h_none = c(en = "  (no simulation sample: run fr_info() to check)", fr = "  (pas d'\u00e9chantillon de simulations : voir fr_info())"),
  ext_note = c(en = "* %s: from the line-up that adds them to the one all polls share, so not directly comparable with the others.",
               fr = "* %s : calcul\u00e9 sur l'offre qui l'ajoute \u00e0 l'offre commune, donc pas directement comparable aux autres."),
  cmp_h2h_outside = c(en = "  %s and %s: not computed (not in the same simulations).",
                      fr = "  %s et %s : non calcul\u00e9 (pas dans les m\u00eames simulations)."),
  cmp_runoff = c(en = "If they meet in the run-off", fr = "S'ils se retrouvent au second tour"),
  cmp_runoff_line = c(en = "  %s vs %s: chance of this run-off %s; %s wins with probability %s%s.",
                      fr = "  %s contre %s : probabilit\u00e9 de ce duel %s ; %s l'emporte avec une probabilit\u00e9 de %s%s."),
  cmp_runoff_share = c(en = " (polls: %s, 90%%: %s)", fr = " (sondages : %s, 90 %% : %s)"),
  cmp_unpolled = c(en = " [never polled: very uncertain]", fr = " [jamais sond\u00e9 : tr\u00e8s incertain]"),
  cmp_runoff_none = c(en = "  %s vs %s: not in the model's run-off table.", fr = "  %s contre %s : absent de la table des seconds tours du mod\u00e8le."),
  cmp_plot = c(en = "Chart: plot(x). Tables: x$today, x$polls, x$forecast, x$head_to_head, x$runoff.",
               fr = "Graphique : plot(x). Tableaux : x$today, x$polls, x$forecast, x$head_to_head, x$runoff."),
  # plots
  p_polls_title = c(en = "First-round voting intentions", fr = "Intentions de vote au premier tour"),
  p_polls_sub = c(en = "Line: poll average with 90%% interval. Dots: individual polls.",
                  fr = "Ligne : moyenne des sondages et intervalle \u00e0 90 %%. Points : sondages publi\u00e9s."),
  p_polls_sub_nopts = c(en = "Poll average with 90%% interval.", fr = "Moyenne des sondages et intervalle \u00e0 90 %%."),
  p_y_share = c(en = "Share of the vote", fr = "Part des voix"),
  p_fc_share = c(en = "Projected first-round share on 18 April 2027", fr = "Score projet\u00e9 au premier tour, 18 avril 2027"),
  p_fc_share_sub = c(en = "Point: central estimate. Bar: 90%% interval. According to the polls.",
                     fr = "Point : estimation centrale. Barre : intervalle \u00e0 90 %%. Selon les sondages."),
  p_fc_first = c(en = "Chance of finishing first in the first round", fr = "Probabilit\u00e9 d'arriver en t\u00eate au premier tour"),
  p_fc_qualify = c(en = "Chance of reaching the run-off", fr = "Probabilit\u00e9 d'acc\u00e9der au second tour"),
  p_fc_win = c(en = "Chance of being elected", fr = "Probabilit\u00e9 d'\u00eatre \u00e9lu"),
  p_fc_prob_sub = c(en = "According to the polls, carried forward to election day.",
                    fr = "Selon les sondages, projet\u00e9s au jour du vote."),
  p_prob = c(en = "Probability", fr = "Probabilit\u00e9"),
  p_hist_title = c(en = "%s: how the forecast has moved", fr = "%s : \u00e9volution de la pr\u00e9vision"),
  p_runoff_title = c(en = "Most likely run-off pairings", fr = "Duels de second tour les plus probables"),
  p_runoff_sub = c(en = "Bar: chance that this pairing happens. Label: favourite and chance of winning it.",
                   fr = "Barre : probabilit\u00e9 du duel. \u00c9tiquette : favori et probabilit\u00e9 de l'emporter."),
  p_runoff_x = c(en = "Chance of this run-off", fr = "Probabilit\u00e9 du duel"),
  p_vs = c(en = "vs", fr = "contre"),
  p_unpolled = c(en = "never polled", fr = "jamais sond\u00e9"),
  p_scen_title = c(en = "Chance of being elected: baseline and scenario", fr = "Probabilit\u00e9 d'\u00eatre \u00e9lu : r\u00e9f\u00e9rence et sc\u00e9nario"),
  p_scen_sub = c(en = "A scenario re-allocates simulated first-round votes; it is not a new model fit.",
                 fr = "Un sc\u00e9nario redistribue des voix simul\u00e9es au premier tour ; ce n'est pas un nouveau mod\u00e8le."),
  # export / cite
  exp_written = c(en = "fr2027: wrote %s", fr = "fr2027 : fichier(s) \u00e9crit(s) %s"),
  exp_readme = c(en = "README", fr = "LISEZMOI"),
  cite_title = c(en = "How to cite and credit these data", fr = "Comment citer et cr\u00e9diter ces donn\u00e9es"),
  cite_project = c(en = "Malouche, D. (%s). FR2027 Electoral Climate: published data, release of %s. https://github.com/malouche/fr2027-data",
                   fr = "Malouche, D. (%s). FR2027 Electoral Climate : donn\u00e9es publi\u00e9es, version du %s. https://github.com/malouche/fr2027-data"),
  cite_licence = c(en = "Licence: CC BY-SA 4.0 (https://creativecommons.org/licenses/by-sa/4.0/). If you republish the data or a table made from them, credit the project and the Wikipedia contributors, and share it under the same licence.",
                   fr = "Licence : CC BY-SA 4.0 (https://creativecommons.org/licenses/by-sa/4.0/deed.fr). Si vous republiez les donn\u00e9es ou un tableau qui en est tir\u00e9, citez le projet et les contributeurs de Wikip\u00e9dia, et partagez-le sous la m\u00eame licence."),
  cite_polls = c(en = "Poll data compiled by Wikipedia contributors (pages on the polls for the 2027 French presidential election).",
                 fr = "Sondages compil\u00e9s par les contributeurs de Wikip\u00e9dia (pages des sondages de l'\u00e9lection pr\u00e9sidentielle fran\u00e7aise de 2027)."),
  cite_chart = c(en = "For a chart: \"%s\"", fr = "Pour un graphique : \u00ab %s \u00bb"),
  cite_package = c(en = "R package: Malouche, D. fr2027: polls, forecasts and scenarios for the 2027 French presidential election. https://malouche.github.io/fr2027/",
                   fr = "Package R : Malouche, D. fr2027 : sondages, pr\u00e9visions et sc\u00e9narios pour la pr\u00e9sidentielle fran\u00e7aise de 2027. https://malouche.github.io/fr2027/"),
  cite_law = c(en = "The polls are published under French law (loi n\u00b0 77-808 of 19 July 1977): no poll-based figure may be published during the ban before each round.",
               fr = "Les sondages sont soumis \u00e0 la loi n\u00b0 77-808 du 19 juillet 1977 : aucun chiffre tir\u00e9 de sondages ne peut \u00eatre publi\u00e9 pendant la p\u00e9riode d'interdiction pr\u00e9c\u00e9dant chaque tour."),
  cite_demo = c(en = "These are the package's fictional demo data: do not publish them as results.",
                fr = "Ce sont les donn\u00e9es fictives de d\u00e9monstration du package : ne les publiez pas comme des r\u00e9sultats.")
)
