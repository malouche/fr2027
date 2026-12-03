test_that("fr_update stages, fills the cache and reports the as-of date", {
  local_fr_cache()
  info <- fr_info()
  expect_s3_class(info, "fr_info")
  expect_true(info$scenarios)
  expect_match(info$as_of, "^\\d{4}-\\d{2}-\\d{2}$")
})

test_that("fr_update leaves the cache untouched when a required file is missing", {
  local_fr_cache()
  before <- fr_info()$retrieved_at
  bad <- withr::local_tempdir()
  file.copy(list.files(testthat::test_path("fixtures"), full.names = TRUE), bad)
  unlink(file.path(bad, "candidates.csv"))
  expect_error(fr_update(bad, quiet = TRUE), "unchanged")
  expect_identical(fr_info()$retrieved_at, before)
  expect_s3_class(fr_candidates(), "data.frame")
})

test_that("fr_update errors clearly without a source or with a bad folder", {
  withr::local_options(fr2027.source = NULL)
  withr::local_envvar(FR2027_SOURCE = "")
  expect_error(fr_update(), "No data source")
  expect_error(fr_update("/no/such/folder"), "not found")
})

test_that("accessors read the cache and filter", {
  local_fr_cache()
  expect_true("cand_a" %in% fr_candidates()$candidate_id)
  p <- fr_polls(candidate = "cand_a", since = "2026-11-01")
  expect_true(nrow(p) > 0)
  expect_true(all(p$candidate_id == "cand_a"))
  expect_true(all(p$fieldwork_end >= as.Date("2026-11-01")))
  expect_error(fr_polls(candidate = "nobody"), "Unknown candidate")
  avg <- fr_poll_average("cand_a")
  expect_s3_class(avg$date, "Date")
  f <- fr_forecast(target = "win", source = "polls")
  expect_true(all(f$target == "win" & f$source == "polls"))
  expect_equal(f$candidate_id[1], f$candidate_id[which.max(f$value)])
  expect_true(all(fr_runoff(polled = TRUE)$polled))
  expect_s3_class(fr_events()$event_date, "Date")
  expect_true(all(c("id", "licence") %in% names(fr_sources())))
})

test_that("reading before any update gives an actionable error", {
  withr::local_options(fr2027.cache = withr::local_tempdir())
  expect_error(fr_candidates(), "fr_update")
})
