test_that("fr_compare gives consistent tables", {
  local_fr_cache()
  x <- fr_compare(c("cand_a", "Candidate C", "B"))
  expect_s3_class(x, "fr_compare")
  expect_identical(x$candidates, c("cand_a", "cand_c", "cand_b"))
  expect_identical(nrow(x$head_to_head), 3L)
  h <- x$head_to_head
  expect_true(all(h$p_a_ahead >= 0 & h$p_a_ahead <= 1))
  expect_true(all(h$gap_q05 <= h$gap & h$gap <= h$gap_q95))
  # the gap today is the difference of the poll averages
  m <- stats::setNames(x$today$mean, x$today$candidate_id)
  expect_equal(h$gap_today, unname(m[h$a] - m[h$b]))
  # the run-off is oriented towards `a`
  ro <- fr_runoff()
  r <- x$runoff[x$runoff$a == "cand_c" & x$runoff$b == "cand_b", ]
  i <- which((ro$candidate_a == "cand_c" & ro$candidate_b == "cand_b") |
             (ro$candidate_a == "cand_b" & ro$candidate_b == "cand_c"))
  want <- if (ro$candidate_a[i] == "cand_c") ro$p_a_wins[i] else ro$p_b_wins[i]
  expect_equal(r$p_a_wins, want)
  expect_true(all(x$forecast$p_win >= 0 & x$forecast$p_win <= 1))
  expect_true(all(x$polls$n_polls > 0))
})

test_that("fr_compare checks its input", {
  local_fr_cache()
  expect_error(fr_compare("cand_a"), "at least two")
  expect_error(fr_compare(c("cand_a", "A")), "at least two")
  expect_error(fr_compare(c("cand_a", "nobody")), "Unknown candidate")
})

test_that("comparison, snapshot and citation print in both languages", {
  local_fr_cache()
  x <- fr_compare(c("cand_a", "cand_b"))
  expect_output(print(x), "DEMO DATA")
  expect_output(print(x), "finishes ahead")
  expect_output(print(fr_snapshot()), "at a glance")
  expect_output(print(fr_cite()), "CC BY-SA 4.0")
  withr::local_options(fr2027.lang = "fr")
  expect_output(print(x), "DÉMONSTRATION")
  expect_output(print(x), "arrive devant")
  expect_output(print(fr_snapshot()), "en bref")
  expect_output(print(fr_cite()), "Licence")
})

test_that("fr_snapshot summarises the race", {
  local_fr_cache()
  s <- fr_snapshot(n = 4)
  expect_s3_class(s, "fr_snapshot")
  expect_identical(nrow(s$forecast), 4L)
  expect_true(all(diff(s$forecast$share) <= 0))
  expect_identical(nrow(s$runoff), 1L)
})
