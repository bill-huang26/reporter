# Development mode for visual checks of output files.
# When TRUE, tests guarded by `dev` are run and output files are written
# to tests/testthat/<type>/ so they can be opened and inspected.
# Must be FALSE on CRAN. Can also be turned on without editing this file:
#   Sys.setenv(rpdev = "true"); devtools::test()
dev <- FALSE

if (identical(tolower(Sys.getenv("rpdev")), "true")) {
  dev <- TRUE
}

if (dev) {
  base_path <- normalizePath(testthat::test_path())
  data_dir <- base_path
} else {
  base_path <- tempdir()
  data_dir <- "."
}
