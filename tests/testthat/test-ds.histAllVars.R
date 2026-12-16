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

test_that("ds.histAllVars writes a PNG for variables with mean 0, all zeros, and skips all-missing variables", {
  mk <- function(shift) {
    data.frame(mean0 = rep(c(-1, 0, 1), 40),
               allzero = rep(0, 120),
               other = rep(c(2, 3, 4, 5), 30) + shift,
               allna = rep(NA_real_, 120))
  }
  srv <- DSLite::newDSLiteServer(tables = list(T1 = mk(0), T2 = mk(1)))
  srv$config(DSLite::defaultDSConfiguration(include = c("dsBase")))
  srv$profile()
  assign("mean0.srv", srv, envir = globalenv())
  on.exit(rm("mean0.srv", envir = globalenv()), add = TRUE)
  lg <- data.frame(server = c("M1", "M2"), url = "mean0.srv", user = "", password = "",
                   table = c("T1", "T2"), options = "", driver = "DSLiteDriver")
  mconns <- DSI::datashield.login(lg, assign = TRUE, symbol = "D")
  on.exit(DSI::datashield.logout(mconns), add = TRUE)

  out <- paste0("histtest_", basename(tempfile()))
  on.exit(unlink(here::here(out), recursive = TRUE), add = TRUE)
  # draws something, so the png device really writes a file
  testthat::local_mocked_bindings(ds.histogram = function(x, ..., method = "none") graphics::plot(1),
                                  .package = "dsBaseClient")
  capture.output(ds.histAllVars(datasources = mconns, path = out))

  for (s in c("M1", "M2")) {
    for (v in c("mean0", "allzero", "other")) {
      expect_true(file.exists(here::here(out, s, paste0(s, "_", v, ".png"))),
                  info = paste(s, v))
    }
    expect_false(file.exists(here::here(out, s, paste0(s, "_allna.png"))))
  }
})
