test_that("the language can be set, read and restored", {
  withr::local_options(fr2027.lang = NULL)
  withr::local_envvar(FR2027_LANG = "fr")
  expect_identical(fr_language(), "fr")
  old <- fr_language("en")
  expect_identical(old, "fr")
  expect_identical(fr_language(), "en")
  expect_identical(fr_language("FR"), "en")        # returns the previous one
  expect_identical(fr_language(), "fr")
  expect_error(fr_language("de"), "fr")
})

test_that("numbers and dates follow the language, not the system locale", {
  withr::local_options(fr2027.lang = "fr")
  expect_identical(.fmt_pct(25.64), "25,6 %")
  expect_identical(.fmt_prob(0.004), "<1 %")
  expect_identical(.fmt_pts(-0.81), "-0,8")
  expect_identical(.fmt_date(as.Date("2027-02-03")), "3 février 2027")
  fr_language("en")
  expect_identical(.fmt_pct(25.64), "25.6%")
  expect_identical(.fmt_prob(c(0.995, 1, NA)), c(">99%", "100%", "-"))
  expect_identical(.fmt_date(as.Date("2027-02-03")), "3 February 2027")
})

test_that("every text exists in both languages with the same placeholders", {
  ph <- function(s) regmatches(s, gregexpr("%[sd]", s))[[1]]
  for (k in names(.fr_dict)) {
    expect_setequal(names(.fr_dict[[k]]), c("en", "fr"))
    expect_identical(ph(.fr_dict[[k]][["en"]]), ph(.fr_dict[[k]][["fr"]]), label = k)
  }
})

test_that("candidates can be named by identifier, name, short name or part of a name", {
  local_fr_cache()
  expect_identical(.fr_ids(c("cand_a", "Candidate B", "c", "CANDIDATE d")),
                   c("cand_a", "cand_b", "cand_c", "cand_d"))
  expect_error(.fr_ids("candidate"), "several candidates")
  expect_error(.fr_ids("nobody"), "Unknown candidate")
  expect_identical(nrow(fr_polls(candidate = "Candidate A")), nrow(fr_polls(candidate = "cand_a")))
  cd <- data.frame(candidate_id = c("melenchon_jeanluc", "philippe_edouard"),
                   name = c("Jean-Luc Mélenchon", "Édouard Philippe"),
                   short_name = c("Mélenchon", "Philippe"))
  expect_identical(.fr_ids(c("melenchon", "édouard philippe", "MELENCHON"), cd),
                   c("melenchon_jeanluc", "philippe_edouard", "melenchon_jeanluc"))
})
