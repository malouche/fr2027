test_that("fr_export writes CSV files and the credit note", {
  local_fr_cache()
  d <- withr::local_tempdir()
  f <- suppressMessages(fr_export(fr_forecast(target = "win"), file.path(d, "win.csv")))
  expect_true(all(file.exists(f)))
  expect_identical(basename(f), c("win.csv", "win_README.txt"))
  back <- utils::read.csv(f[1])
  expect_identical(nrow(back), nrow(fr_forecast(target = "win")))
  expect_true(any(grepl("CC BY-SA 4.0", readLines(f[2], encoding = "UTF-8"))))

  g <- suppressMessages(fr_export(fr_compare(c("cand_a", "cand_b")), file.path(d, "ab.csv"), excel = TRUE))
  expect_identical(length(g), 6L)
  expect_identical(readBin(g[1], "raw", 3), as.raw(c(0xef, 0xbb, 0xbf)))   # byte-order mark for Excel
  expect_match(readLines(g[1], 1, warn = FALSE), ";")

  withr::local_options(fr2027.lang = "fr")
  h <- suppressMessages(fr_export(fr_snapshot(), file.path(d, "bref.csv")))
  expect_true(any(grepl("LISEZMOI", h)))
  expect_error(fr_export(1:3, file.path(d, "x.csv")), "data frame")
})
