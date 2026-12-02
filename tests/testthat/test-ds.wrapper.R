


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
  expect_error(ds.wrapper(df = "D", ds_function = ds.class, datasources = "Server1"),
               "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
  expect_error(ds.wrapper(df = "D", ds_function = ds.class, datasources = list(1, 2)),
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
  expect_error(ds.wrapper(df = "NotThere", ds_function = ds.class, datasources = conns[1]))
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

test_that("ds.wrapper on the first server gives one column of classes for the four variables", {
  res <- ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1])
  expect_equal(dim(res), c(4L, 1L))
  expect_equal(colnames(res), "Server1.class")
  expect_equal(res$Server1.class, c("integer", "factor", "integer", "numeric"))
})

test_that("ds.wrapper with save = TRUE signals a message naming the saved file and the working directory", {
  old_wd <- setwd(tempdir())
  on.exit(setwd(old_wd), add = TRUE)
  if (file.exists("ds.class_overview.csv")) file.remove("ds.class_overview.csv")
  expect_message(ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1], save = TRUE),
                 paste0("The overview file 'ds.class_overview.csv' has been saved at ", getwd(), "."),
                 fixed = TRUE)
  expect_true(file.exists("ds.class_overview.csv"))
  file.remove("ds.class_overview.csv")
})

test_that("ds.wrapper with save = FALSE writes no csv file and signals no message", {
  old_wd <- setwd(tempdir())
  on.exit(setwd(old_wd), add = TRUE)
  if (file.exists("ds.class_overview.csv")) file.remove("ds.class_overview.csv")
  expect_no_message(res <- ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1], save = FALSE))
  expect_false(file.exists("ds.class_overview.csv"))
  expect_equal(res$Server1.class, c("integer", "factor", "integer", "numeric"))
})

test_that("ds.wrapper errors when datasources is not a list at all", {
  expect_error(ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[[1]]),
               "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
})

test_that("ds.wrapper errors when ds_function is given as a function object rather than a string", {
  expect_error(ds.wrapper(df = "D", ds_function = dsBaseClient::ds.class, datasources = conns[1]),
               "ds_function must be a single string, e.g. 'ds.class'", fixed = TRUE)
})

test_that("ds.wrapper works on an assigned subset data.frame with fewer columns", {
  dsBaseClient::ds.dataFrameSubset(df.name = "D", V1.name = "D$Age", V2.name = "0", Boolean.operator = ">", keep.cols = c(1, 3), newobj = "Dsub", datasources = conns[1:2])
  res <- ds.wrapper(df = "Dsub", ds_function = "ds.class", datasources = conns[1:2])
  expect_equal(dim(res), c(2L, 2L))
  expect_equal(rownames(res), c("ID", "Age"))
  expect_equal(colnames(res), c("Server1.class", "Server2.class"))
  expect_equal(res$Server1.class, c("integer", "integer"))
  expect_equal(res$Server2.class, c("integer", "integer"))
})

test_that("ds.wrapper column names are built from the connection name and the part of ds_function after the dot", {
  res <- ds.wrapper(df = "D", ds_function = "ds.numNA", datasources = conns[c(2, 3)])
  expect_equal(colnames(res), c("Server2.numNA", "Server3.numNA"))
  expect_equal(dim(res), c(4L, 2L))
  expect_equal(unname(unlist(res$Server2.numNA)), c(0, 3, 0, 3))
  expect_equal(unname(unlist(res$Server3.numNA)), c(0, 0, 0, 3))
})
