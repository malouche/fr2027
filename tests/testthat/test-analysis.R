test_that("fr_pollsters reports house effects, agreement, scatter and latest polls", {
  local_fr_cache()
  p <- fr_pollsters()
  expect_s3_class(p, "fr_pollsters")
  expect_true(all(c("house", "agreement", "dispersion", "latest") %in% names(p)))
  expect_output(print(p), "House effects")
  expect_output(print(p), "Kendall")
  one <- fr_pollsters("cand_a")
  expect_true(all(one$house$candidate_id == "cand_a"))
  expect_error(fr_pollsters("nobody-here"), "Unknown candidate")
  pdf(NULL); on.exit(dev.off())
  expect_s3_class(plot(p), "ggplot")
  fr_language("fr")
  expect_output(print(p), "Effets d'institut")
})

test_that("fr_trend reports speed, pace, order changes and moves", {
  local_fr_cache()
  tr <- fr_trend()
  expect_s3_class(tr, "fr_trend")
  expect_true(nrow(tr$speed) <= 11)
  expect_true(all(tr$changes$metric == "poll_average"))
  expect_output(print(tr), "Momentum")
  expect_output(print(tr), "Could the order change")
  expect_equal(unique(fr_trend(c("cand_a", "cand_b"))$speed$candidate_id), c("cand_a", "cand_b"))
  pdf(NULL); on.exit(dev.off())
  expect_s3_class(plot(tr), "ggplot")
  fr_language("fr")
  expect_output(print(tr), "Dynamique")
})

test_that("fr_attention filters and charts the page views", {
  local_fr_cache()
  a <- fr_attention("cand_a", since = "2026-11-01")
  expect_true(all(a$candidate_id == "cand_a") && all(a$date >= as.Date("2026-11-01")))
  expect_type(a$spike_fr, "logical")
  expect_s3_class(fr_plot_attention(), "ggplot")
})

test_that("an older local copy without the new tables says what to do", {
  local_fr_cache()
  unlink(file.path(fr_data_dir(), c("pollster_house.csv", "dynamics_speed.csv", "attention.csv")))
  expect_error(fr_pollsters(), "fr_update")
  expect_error(fr_trend(), "fr_update")
  expect_error(fr_attention(), "fr_update")
  expect_no_error(fr_polls())            # the rest still works
})

test_that("fr_trend reads one window and one switch variant when the release has several", {
  local_fr_cache()
  d <- fr_data_dir()
  rd <- function(f) utils::read.csv(file.path(d, f), stringsAsFactors = FALSE)
  wr <- function(x, f) utils::write.csv(x, file.path(d, f), row.names = FALSE)
  sp <- rd("dynamics_speed.csv"); sp30 <- sp; sp30$window_days <- 30; sp30$speed <- sp30$speed + 1
  wr(rbind(sp, sp30), "dynamics_speed.csv")
  ch <- rd("dynamics_chances.csv"); ch30 <- ch; ch30$window_days <- 30
  wr(rbind(ch, ch30), "dynamics_chances.csv")
  sw <- rd("dynamics_switch.csv"); sw$with_error <- TRUE; sw2 <- sw; sw2$with_error <- FALSE
  wr(rbind(sw, sw2), "dynamics_switch.csv")
  tr <- fr_trend()
  expect_false(anyDuplicated(tr$speed$candidate_id) > 0)
  expect_false(anyDuplicated(tr$chances[c("candidate_id", "quantity")]) > 0)
  expect_false(anyDuplicated(tr$switch[c("ahead", "behind")]) > 0)
  expect_true(all(tr$speed$window_days == 14))
  expect_output(print(tr), "Momentum")
})

test_that("a candidate outside the reference line-up is shown, ranked, and does not crash", {
  local_fr_cache()
  d <- fr_data_dir()
  rd <- function(f) utils::read.csv(file.path(d, f), stringsAsFactors = FALSE)
  wr <- function(x, f) utils::write.csv(x, file.path(d, f), row.names = FALSE)
  sp <- rd("dynamics_speed.csv")
  top <- sp$candidate_id[which.max(sp$level)]
  wr(sp[sp$candidate_id != top, ], "dynamics_speed.csv")
  for (f in c("dynamics_chances.csv", "dynamics_switch.csv")) {
    x <- rd(f)
    keep <- if ("ahead" %in% names(x)) x$ahead != top & x$behind != top else x$candidate_id != top
    wr(x[keep, ], f)
  }
  tr <- fr_trend()
  expect_true(top %in% tr$candidates)
  expect_output(print(tr), "No speed or order")
  expect_output(print(fr_trend(top)), "No speed or order")
  expect_error(plot(fr_trend(top)), "No speed or order")
})

test_that("fr_compare shows the forecast of a candidate outside the reference line-up", {
  local_fr_cache()
  f <- file.path(fr_data_dir(), "forecast_latest.csv")
  x <- utils::read.csv(f, stringsAsFactors = FALSE)
  core <- unique(x$candidate_id[x$lineup == "core"])
  id <- core[1]
  x$lineup[x$candidate_id == id & x$lineup == "core"] <- paste0("core+", id)
  utils::write.csv(x, f, row.names = FALSE, na = "")
  cmp <- fr_compare(c(id, core[2]))
  expect_identical(cmp$forecast$extended, c(TRUE, FALSE))
  expect_false(anyNA(cmp$forecast$share))
  expect_output(print(cmp), "not directly comparable")
})

test_that("snapshot and forecast charts keep a candidate outside the reference line-up, starred", {
  local_fr_cache()
  f <- file.path(fr_data_dir(), "forecast_latest.csv")
  x <- utils::read.csv(f, stringsAsFactors = FALSE)
  s <- x[x$lineup == "core" & x$target == "share", ]
  id <- s$candidate_id[which.max(s$value)]
  x$lineup[x$candidate_id == id & x$lineup == "core"] <- paste0("core+", id)
  utils::write.csv(x, f, row.names = FALSE, na = "")
  snap <- fr_snapshot()
  expect_true(id %in% snap$forecast$candidate_id)
  expect_output(print(snap), "not directly comparable")
  pdf(NULL); on.exit(dev.off())
  for (t in c("share", "win")) {
    g <- fr_plot_forecast(t)
    expect_true(any(grepl("*", levels(g$data$candidate), fixed = TRUE)))
    expect_match(g$labels$caption, "not directly")
    print(g)
  }
})

test_that("the leading candidates always include the strongest riser", {
  pa <- data.frame(date = rep(as.Date(c("2026-11-01", "2026-12-01")), each = 3),
                   candidate_id = rep(c("a", "b", "c"), 2), mean = c(30, 10, 2, 30, 10, 8))
  expect_equal(.fr_leading(c("a", "b", "c"), 2, pa), c("a", "b", "c"))
  pa$mean[6] <- 2
  expect_equal(.fr_leading(c("a", "b", "c"), 2, pa), c("a", "b"))
})

