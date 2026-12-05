test_that("every chart builds, with the demo warning and the credit line", {
  local_fr_cache()
  pdf(NULL); on.exit(dev.off())
  plots <- list(fr_plot_polls(), fr_plot_polls(c("cand_a", "cand_b"), points = FALSE),
                fr_plot_forecast("share"), fr_plot_forecast("win"), fr_plot_forecast("qualify"),
                fr_plot_history(), fr_plot_history("share", candidates = "cand_c"),
                fr_plot_runoff(), plot(fr_compare(c("cand_a", "cand_b"))))
  for (g in plots) {
    expect_s3_class(g, "ggplot")
    expect_no_error(ggplot2::ggplot_build(g))
    expect_match(g$labels$caption, "FICTIONAL DEMO DATA")
    expect_match(g$labels$caption, "CC BY-SA 4.0")
  }
})

test_that("chart labels follow the language", {
  local_fr_cache()
  withr::local_options(fr2027.lang = "fr")
  g <- fr_plot_forecast("win")
  expect_match(g$labels$title, "élu")
  expect_match(g$labels$caption, "DONNÉES FICTIVES")
})
