# Each test file works on its own throw-away cache filled from the fixtures.
local_fr_cache <- function(env = parent.frame()) {
  cache <- withr::local_tempdir(.local_envir = env)
  withr::local_options(fr2027.cache = cache, .local_envir = env)
  fr_update(testthat::test_path("fixtures"), quiet = TRUE)
  invisible(cache)
}
