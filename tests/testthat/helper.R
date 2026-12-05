# Each test file works on its own throw-away cache filled from the synthetic demo data.
local_fr_cache <- function(env = parent.frame()) {
  cache <- withr::local_tempdir(.local_envir = env)
  withr::local_options(fr2027.cache = cache, fr2027.lang = "en", .local_envir = env)
  fr_update(fr_demo(), quiet = TRUE)
  invisible(cache)
}
