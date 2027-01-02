test_that("fr_tour runs on a temporary copy and leaves the user's data alone", {
  local_fr_cache()
  before <- fr_data_dir()
  files <- list.files(before)
  pdf(NULL); on.exit(dev.off())
  expect_output(fr_tour(pause = FALSE), "Step 6 of 6")
  expect_output(fr_tour(pause = FALSE, lang = "fr"), "Étape 6 sur 6")
  expect_identical(fr_data_dir(), before)
  expect_identical(list.files(before), files)
  expect_identical(fr_language(), "en")        # the tour's language does not stick
})

test_that("fr_data_dir sets the folder for the session", {
  withr::local_envvar(R_USER_CACHE_DIR = withr::local_tempdir())   # never the real cache
  withr::local_options(fr2027.cache = NULL, fr2027.lang = "en")
  d <- file.path(withr::local_tempdir(), "my", "data")
  old <- fr_data_dir(d)
  expect_true(dir.exists(d))
  expect_identical(fr_data_dir(), normalizePath(d, winslash = "/"))
  fr_update(fr_demo(), quiet = TRUE)
  expect_true(file.exists(file.path(d, "manifest.json")))
  fr_data_dir(old)
  same <- function(p) normalizePath(p, winslash = "/", mustWork = FALSE)   # Windows: / vs \\
  expect_identical(same(fr_data_dir()), same(old))
})

test_that("the update message says what was loaded, where, and warns when real data are replaced", {
  local_fr_cache()
  expect_message(fr_update(fr_demo()), "fictional demo data loaded")
  expect_message(fr_update(fr_demo()), "Stored in")
  # pretend the cache holds real data, then load the demo over it
  m <- jsonlite::fromJSON(file.path(fr_data_dir(), "metadata.json"))
  m$synthetic <- FALSE
  writeLines(jsonlite::toJSON(m, auto_unbox = TRUE), file.path(fr_data_dir(), "metadata.json"))
  expect_message(fr_update(fr_demo()), "replaced the real data")
  expect_output(print(fr_info()), "Fictional demo data")
})

test_that("fr_tour uses real data already in the folder, read only", {
  local_fr_cache()
  # pretend the folder holds real data
  f <- file.path(fr_data_dir(), "metadata.json")
  m <- jsonlite::fromJSON(f); m$synthetic <- FALSE
  writeLines(jsonlite::toJSON(m, auto_unbox = TRUE), f)
  before <- tools::md5sum(list.files(fr_data_dir(), full.names = TRUE))
  pdf(NULL); on.exit(dev.off())
  expect_output(fr_tour(pause = FALSE), "real data in your folder")
  expect_identical(tools::md5sum(list.files(fr_data_dir(), full.names = TRUE)), before)
})
