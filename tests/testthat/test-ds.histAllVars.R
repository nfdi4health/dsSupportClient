test_that("ds.histAllVars errors when datasources is not a list of DSConnection objects", {
  expect_error(ds.histAllVars(datasources = "Server1"),
               "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
})

test_that("ds.histAllVars errors on a list of non-DSConnection elements without creating a histograms directory", {
  old_wd <- setwd(tempdir())
  on.exit(setwd(old_wd), add = TRUE)
  if (dir.exists("histograms")) unlink("histograms", recursive = TRUE)
  expect_error(ds.histAllVars(datasources = list(1, 2)),
               "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
  expect_false(dir.exists("histograms"))
  expect_equal(normalizePath(getwd()), normalizePath(tempdir()))
})

test_that("ds.histAllVars writes per-study PNGs under path, passes method to both calls and keeps the working directory", {
  skip_if_not(exists("conns"))
  out <- paste0("histtest_", basename(tempfile()))
  on.exit(unlink(here::here(out), recursive = TRUE), add = TRUE)
  wd <- getwd()
  methods_used <- character()
  fake_hist <- function(x, ..., method = "none") {
    methods_used <<- c(methods_used, method)
    invisible(NULL)
  }
  testthat::local_mocked_bindings(ds.histogram = fake_hist, .package = "dsBaseClient")
  expect_output(ds.histAllVars(datasources = conns["Server1"], method = "probabilistic", path = out))
  expect_true(dir.exists(here::here(out, "Server1")))
  expect_true(length(methods_used) > 0)
  expect_true(all(methods_used == "probabilistic"))
  expect_equal(getwd(), wd)
})

test_that("ds.histAllVars leaves the working directory unchanged after an error", {
  wd <- getwd()
  expect_error(ds.histAllVars(datasources = list(1)))
  expect_equal(getwd(), wd)
})

test_that("ds.histAllVars uses method \"deterministic\" by default in both ds.histogram calls", {
  out <- paste0("histtest_", basename(tempfile()))
  on.exit(unlink(here::here(out), recursive = TRUE), add = TRUE)
  methods_used <- character()
  testthat::local_mocked_bindings(ds.histogram = function(x, ..., method = "none") {
    methods_used <<- c(methods_used, method)
    invisible(NULL)
  }, .package = "dsBaseClient")
  expect_output(ds.histAllVars(datasources = conns["Server1"], path = out))
  expect_equal(length(methods_used), 6)
  expect_true(all(methods_used == "deterministic"))
})

test_that("ds.histAllVars resolves path relative to the project root, not the current working directory", {
  out <- paste0("histtest_", basename(tempfile()))
  on.exit(unlink(here::here(out), recursive = TRUE), add = TRUE)
  old_wd <- setwd(tempdir())
  on.exit(setwd(old_wd), add = TRUE)
  testthat::local_mocked_bindings(ds.histogram = function(x, ..., method = "none") invisible(NULL), .package = "dsBaseClient")
  expect_output(ds.histAllVars(datasources = conns["Server1"], path = out))
  expect_true(dir.exists(here::here(out, "Server1")))
  expect_false(dir.exists(file.path(tempdir(), out)))
  expect_equal(normalizePath(getwd()), normalizePath(tempdir()))
})

test_that("ds.histAllVars uses the df argument to build the variable names passed to ds.histogram", {
  out <- paste0("histtest_", basename(tempfile()))
  on.exit(unlink(here::here(out), recursive = TRUE), add = TRUE)
  DSI::datashield.assign.table(conns["Server1"], "E", "Data1")
  vars_used <- character()
  testthat::local_mocked_bindings(ds.histogram = function(x, ..., method = "none") {
    vars_used <<- c(vars_used, x)
    invisible(NULL)
  }, .package = "dsBaseClient")
  expect_output(ds.histAllVars(datasources = conns["Server1"], path = out, df = "E"))
  expect_equal(vars_used, rep(c("E$ID", "E$Age", "E$Weight"), each = 2))
  expect_true(dir.exists(here::here(out, "Server1")))
})

test_that("ds.histAllVars errors when df names a data frame that does not exist on the server", {
  out <- paste0("histtest_", basename(tempfile()))
  on.exit(unlink(here::here(out), recursive = TRUE), add = TRUE)
  expect_error(ds.histAllVars(datasources = conns["Server1"], path = out, df = "NotThere"))
})

test_that("ds.histAllVars returns NULL invisibly", {
  out <- paste0("histtest_", basename(tempfile()))
  on.exit(unlink(here::here(out), recursive = TRUE), add = TRUE)
  testthat::local_mocked_bindings(ds.histogram = function(x, ..., method = "none") invisible(NULL), .package = "dsBaseClient")
  expect_output(res <- ds.histAllVars(datasources = conns["Server1"], path = out))
  expect_null(res)
})
