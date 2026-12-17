test_that("ds.summaryVars errors when datasources is not a list of DSConnection objects", {
  expect_error(ds.summaryVars(df = "D", datasources = "Server1"),
               "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
})

test_that("ds.summaryVars skips a character column so Study4 has no Weight row", {
  res <- ds.summaryVars(df = "D", datasources = conns[4])
  expect_named(res, "Server4")
  expect_equal(rownames(res[[1]]), c("ID", "Age"))
  expect_false("Weight" %in% rownames(res[[1]]))
  expect_false("Sex" %in% rownames(res[[1]]))
})

test_that("ds.summaryVars standard deviation for ID equals sqrt of ds.var for the same variable", {
  res <- ds.summaryVars(df = "D", datasources = conns[1])[[1]]
  expected_sd <- sqrt(ds.var("D$ID", datasources = conns[1])[["Variance.by.Study"]][1])
  expect_equal(as.numeric(res["ID", "Standard deviation"]), as.numeric(expected_sd))
  expect_equal(as.numeric(res["ID", "Standard deviation"]), sd(1:29))
})

test_that("ds.summaryVars with save=TRUE writes one csv file per server and prints a message", {
  old_wd <- setwd(tempdir())
  on.exit(setwd(old_wd), add = TRUE)
  if (file.exists("Server1_summary.csv")) file.remove("Server1_summary.csv")
  expect_output(res <- ds.summaryVars(df = "D", datasources = conns[1], save = TRUE),
                "Server1_summary.csv")
  expect_true(file.exists("Server1_summary.csv"))
  written <- read.csv("Server1_summary.csv", row.names = 1, check.names = FALSE)
  expect_equal(rownames(written), c("ID", "Age", "Weight"))
  expect_equal(nrow(written), 3L)
  file.remove("Server1_summary.csv")
})

test_that("ds.summaryVars errors when the data.frame name does not exist on the server", {
  expect_error(ds.summaryVars(df = "NotThere", datasources = conns[1]))
})

test_that("ds.summaryVars with save = TRUE and path writes the csv into that folder, not the working directory", {
  out <- withr::local_tempdir()
  wd  <- withr::local_tempdir()
  withr::local_dir(wd)
  invisible(capture.output(
    res <- ds.summaryVars(df = "D", datasources = conns[1:2], save = TRUE, path = out)))
  expect_true(file.exists(file.path(out, "Server1_summary.csv")))
  expect_true(file.exists(file.path(out, "Server2_summary.csv")))
  expect_length(list.files(wd), 0L)
  written <- read.csv(file.path(out, "Server1_summary.csv"), row.names = 1, check.names = FALSE)
  expect_equal(rownames(written), c("ID", "Age", "Weight"))
  expect_equal(normalizePath(getwd()), normalizePath(wd))
})

test_that("ds.summaryVars without path still writes to the working directory", {
  wd <- withr::local_tempdir()
  withr::local_dir(wd)
  invisible(capture.output(ds.summaryVars(df = "D", datasources = conns[1], save = TRUE)))
  expect_true(file.exists(file.path(wd, "Server1_summary.csv")))
})

test_that("ds.summaryVars with path but save = FALSE writes nothing", {
  out <- withr::local_tempdir()
  ds.summaryVars(df = "D", datasources = conns[1], path = out)
  expect_length(list.files(out), 0L)
})

test_that("ds.summaryVars returns one named element per connection with the numeric columns of each study", {
  res <- ds.summaryVars(df = "D", datasources = conns)
  expect_length(res, 4L)
  expect_named(res, c("Server1", "Server2", "Server3", "Server4"))
  expect_equal(rownames(res[["Server1"]]), c("ID", "Age", "Weight"))
  expect_equal(rownames(res[["Server2"]]), c("ID", "Age", "Weight"))
  expect_equal(rownames(res[["Server3"]]), c("ID", "Age", "Weight"))
  expect_equal(rownames(res[["Server4"]]), c("ID", "Age"))
  expect_true("Standard deviation" %in% colnames(res[["Server1"]]))
})

test_that("ds.summaryVars printed save message contains the normalized path of the output folder", {
  out <- withr::local_tempdir()
  expect_output(ds.summaryVars(df = "D", datasources = conns[1], save = TRUE, path = out),
                normalizePath(out), fixed = TRUE)
  expect_true(file.exists(file.path(out, "Server1_summary.csv")))
})

test_that("ds.summaryVars errors when save = TRUE and path does not exist", {
  out <- file.path(withr::local_tempdir(), "no_such_folder")
  expect_false(dir.exists(out))
  expect_error(ds.summaryVars(df = "D", datasources = conns[1], save = TRUE, path = out))
})

test_that("ds.summaryVars written csv keeps the same values as the returned summary for Study1", {
  out <- withr::local_tempdir()
  invisible(capture.output(
    res <- ds.summaryVars(df = "D", datasources = conns[1], save = TRUE, path = out)))
  written <- read.csv(file.path(out, "Server1_summary.csv"), row.names = 1, check.names = FALSE)
  expect_equal(rownames(written), rownames(res[[1]]))
  expect_equal(colnames(written), colnames(res[[1]]))
  expect_equal(as.numeric(written["ID", "Standard deviation"]),
               as.numeric(res[[1]]["ID", "Standard deviation"]))
})

test_that("ds.summaryVars errors when datasources is an empty list", {
  expect_error(ds.summaryVars(df = "D", datasources = list()))
})
