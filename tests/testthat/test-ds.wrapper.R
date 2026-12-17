


test_that("ds.wrapper Errors", {
  case1 <- ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1:3])
  
  df_comparison <- data.frame(Server1.class = c("integer", "factor", "integer", "numeric"),
                              Server2.class = c("integer", "factor", "integer", "numeric"),
                              Server3.class = c("integer", "factor", "integer", "numeric"))
  
  row.names(df_comparison) <- c("ID", "Sex", "Age", "Weight")
  
  expect_equal(case1, df_comparison)
  
  case2 <- ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[c(1:4)])
  
  df_comparison2 <- data.frame(Server1.class = c("integer", "factor", "integer", "numeric"),
                               Server2.class = c("integer", "factor", "integer", "numeric"),
                               Server3.class = c("integer", "factor", "integer", "numeric"),
                               Server4.class = c("integer", "factor", "integer", "character"))
  
  row.names(df_comparison2) <- c("ID", "Sex", "Age", "Weight")
  
  expect_equal(case2, df_comparison2)
})

test_that("ds.wrapper errors when ds_function is NULL", {
  expect_error(ds.wrapper(df = "D", ds_function = NULL, datasources = conns[1]),
               "You need to specify an aggregate DataSHIELD function.", fixed = TRUE)
})

test_that("ds.wrapper errors when datasources is not a list of DSConnection objects", {
  expect_error(ds.wrapper(df = "D", ds_function = "ds.class", datasources = "Server1"),
               "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
  expect_error(ds.wrapper(df = "D", ds_function = "ds.class", datasources = list(1, 2)),
               "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
})

test_that("ds.wrapper with a single datasource returns a one-column data.frame of variable classes", {
  res <- ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1])
  expect_equal(dim(res), c(4L, 1L))
  expect_equal(colnames(res), "Server1.class")
  expect_equal(rownames(res), c("ID", "Sex", "Age", "Weight"))
  expect_equal(res$Server1.class, c("integer", "factor", "integer", "numeric"))
})

test_that("ds.wrapper with ds.numNA returns the number of missing values per variable for all four servers", {
  res <- ds.wrapper(df = "D", ds_function = "ds.numNA", datasources = conns)
  expect_equal(dim(res), c(4L, 4L))
  expect_equal(colnames(res), c("Server1.numNA", "Server2.numNA", "Server3.numNA", "Server4.numNA"))
  expect_equal(rownames(res), c("ID", "Sex", "Age", "Weight"))
  expect_equal(unname(unlist(res$Server1.numNA)), c(0, 2, 1, 2))
  expect_equal(unname(unlist(res$Server2.numNA)), c(0, 3, 0, 3))
  expect_equal(unname(unlist(res$Server3.numNA)), c(0, 0, 0, 3))
  expect_equal(unname(unlist(res$Server4.numNA)), c(0, 0, 0, 0))
})

test_that("ds.wrapper with save = TRUE writes a csv overview file containing the summary", {
  old_wd <- setwd(tempdir())
  on.exit(setwd(old_wd), add = TRUE)
  if (file.exists("ds.class_overview.csv")) file.remove("ds.class_overview.csv")
  res <- ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1:2], save = TRUE)
  expect_true(file.exists("ds.class_overview.csv"))
  written <- read.csv("ds.class_overview.csv", row.names = 1)
  expect_equal(dim(written), c(4L, 2L))
  expect_equal(rownames(written), c("ID", "Sex", "Age", "Weight"))
  expect_equal(written$Server1.class, c("integer", "factor", "integer", "numeric"))
  expect_equal(written$Server2.class, c("integer", "factor", "integer", "numeric"))
  expect_equal(res, written)
  file.remove("ds.class_overview.csv")
})

test_that("ds.wrapper column order follows the order of the supplied datasources", {
  res <- ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[c(4, 1)])
  expect_equal(colnames(res), c("Server4.class", "Server1.class"))
  expect_equal(res$Server4.class, c("integer", "factor", "integer", "character"))
  expect_equal(res$Server1.class, c("integer", "factor", "integer", "numeric"))
  expect_equal(rownames(res), c("ID", "Sex", "Age", "Weight"))
})

test_that("ds.wrapper errors when the data.frame name does not exist on the server", {
  expect_error(ds.wrapper(df = "NotThere", ds_function = "ds.class", datasources = conns[1]))
})

test_that("ds.wrapper errors when ds_function is not a single string", {
  expect_error(ds.wrapper(df = "D", ds_function = c("ds.class", "ds.numNA"), datasources = conns[1]),
               "ds_function must be a single string, e.g. 'ds.class'", fixed = TRUE)
})

test_that("ds.wrapper errors when the named function does not exist", {
  expect_error(ds.wrapper(df = "D", ds_function = "ds.notAFunction", datasources = conns[1]),
               "Function 'ds.notAFunction' not found", fixed = TRUE)
})

test_that("ds.wrapper with ds.length returns the number of elements per variable for the first two servers", {
  res <- ds.wrapper(df = "D", ds_function = "ds.length", datasources = conns[1:2])
  expect_equal(dim(res), c(4L, 2L))
  expect_equal(colnames(res), c("Server1.length", "Server2.length"))
  expect_equal(rownames(res), c("ID", "Sex", "Age", "Weight"))
  expect_equal(unname(unlist(res$Server1.length)), rep(29, 4))
  expect_equal(unname(unlist(res$Server2.length)), rep(29, 4))
})

test_that("ds.wrapper defaults df to 'D' and datasources to the connections found, returning classes for all four servers", {
  res <- ds.wrapper(ds_function = "ds.class")
  expect_equal(dim(res), c(4L, 4L))
  expect_equal(colnames(res), c("Server1.class", "Server2.class", "Server3.class", "Server4.class"))
  expect_equal(rownames(res), c("ID", "Sex", "Age", "Weight"))
  expect_equal(res$Server1.class, c("integer", "factor", "integer", "numeric"))
  expect_equal(res$Server4.class, c("integer", "factor", "integer", "character"))
})

test_that("ds.wrapper with save = TRUE prints the message naming the saved overview file", {
  old_wd <- setwd(tempdir())
  on.exit(setwd(old_wd), add = TRUE)
  if (file.exists("ds.length_overview.csv")) file.remove("ds.length_overview.csv")
  expect_output(ds.wrapper(df = "D", ds_function = "ds.length", datasources = conns[1], save = TRUE),
                "ds.length_overview.csv", fixed = TRUE)
  expect_true(file.exists("ds.length_overview.csv"))
  written <- read.csv("ds.length_overview.csv", row.names = 1)
  expect_equal(dim(written), c(4L, 1L))
  expect_equal(written$Server1.length, rep(29, 4))
  file.remove("ds.length_overview.csv")
})

test_that("ds.wrapper errors when ds_function names a function that is not a DataSHIELD client function", {
  expect_error(ds.wrapper(df = "D", ds_function = "sum", datasources = conns[1]))
})

test_that("ds.wrapper errors when ds_function is not a character vector", {
  expect_error(ds.wrapper(df = "D", ds_function = 42, datasources = conns[1]),
               "ds_function must be a single string, e.g. 'ds.class'", fixed = TRUE)
})

test_that("ds.wrapper with save = TRUE and path writes the csv into that folder, not the working directory", {
  out <- withr::local_tempdir()
  wd  <- withr::local_tempdir()
  withr::local_dir(wd)
  invisible(capture.output(
    res <- ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1:2],
                      save = TRUE, path = out)))
  expect_true(file.exists(file.path(out, "ds.class_overview.csv")))
  expect_length(list.files(wd), 0L)
  written <- read.csv(file.path(out, "ds.class_overview.csv"), row.names = 1)
  expect_equal(rownames(written), c("ID", "Sex", "Age", "Weight"))
  expect_equal(written$Server1.class, c("integer", "factor", "integer", "numeric"))
  expect_equal(normalizePath(getwd()), normalizePath(wd))
})

test_that("ds.wrapper without path still writes to the working directory", {
  wd <- withr::local_tempdir()
  withr::local_dir(wd)
  invisible(capture.output(ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1], save = TRUE)))
  expect_true(file.exists(file.path(wd, "ds.class_overview.csv")))
})

test_that("ds.wrapper with path but save = FALSE writes nothing", {
  out <- withr::local_tempdir()
  ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1], path = out)
  expect_length(list.files(out), 0L)
})

test_that("ds.wrapper errors when save = TRUE and path names a folder that does not exist", {
  missing_dir <- file.path(withr::local_tempdir(), "no_such_folder")
  expect_false(dir.exists(missing_dir))
  expect_error(ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1], save = TRUE, path = missing_dir))
})

test_that("ds.wrapper writes the same table it returns when path is an absolute folder", {
  out <- withr::local_tempdir()
  invisible(capture.output(
    res <- ds.wrapper(df = "D", ds_function = "ds.numNA", datasources = conns[1:3], save = TRUE, path = out)
  ))
  expect_equal(list.files(out), "ds.numNA_overview.csv")
  written <- read.csv(file.path(out, "ds.numNA_overview.csv"), row.names = 1)
  expect_equal(dim(written), c(4L, 3L))
  expect_equal(rownames(written), c("ID", "Sex", "Age", "Weight"))
  expect_equal(colnames(written), c("Server1.numNA", "Server2.numNA", "Server3.numNA"))
  expect_equal(written$Server1.numNA, c(0, 2, 1, 2))
  expect_equal(written$Server2.numNA, c(0, 3, 0, 3))
  expect_equal(written$Server3.numNA, c(0, 0, 0, 3))
  expect_equal(dim(res), c(4L, 3L))
})

test_that("ds.wrapper save = TRUE with a relative path writes into that subfolder of the working directory", {
  wd <- withr::local_tempdir()
  withr::local_dir(wd)
  dir.create("sub")
  invisible(capture.output(ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1], save = TRUE, path = "sub")))
  expect_true(file.exists(file.path(wd, "sub", "ds.class_overview.csv")))
  expect_equal(list.files(wd), "sub")
  written <- read.csv(file.path(wd, "sub", "ds.class_overview.csv"), row.names = 1)
  expect_equal(written$Server1.class, c("integer", "factor", "integer", "numeric"))
})

test_that("ds.wrapper overwrites an existing overview file in the given folder", {
  out <- withr::local_tempdir()
  writeLines("stale content", file.path(out, "ds.class_overview.csv"))
  invisible(capture.output(ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1:2], save = TRUE, path = out)))
  written <- read.csv(file.path(out, "ds.class_overview.csv"), row.names = 1)
  expect_equal(dim(written), c(4L, 2L))
  expect_equal(colnames(written), c("Server1.class", "Server2.class"))
  expect_equal(written$Server2.class, c("integer", "factor", "integer", "numeric"))
})
