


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

test_that("ds.wrapper no longer accepts a save argument", {
  expect_error(ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1], save = TRUE),
               "unused argument", fixed = TRUE)
})

test_that("ds.wrapper writes no csv file into the working directory", {
  tmp <- file.path(tempdir(), "wrapper_nosave")
  dir.create(tmp, showWarnings = FALSE)
  old_wd <- setwd(tmp)
  on.exit(setwd(old_wd), add = TRUE)
  res <- ds.wrapper(df = "D", ds_function = "ds.class", datasources = conns[1:2])
  expect_equal(dim(res), c(4L, 2L))
  expect_equal(list.files(tmp), character(0))
  expect_false(file.exists("ds.class_overview.csv"))
})

test_that("ds.wrapper uses the default datasources when datasources is NULL", {
  res <- ds.wrapper(df = "D", ds_function = "ds.class")
  expect_equal(dim(res), c(4L, 4L))
  expect_equal(colnames(res), c("Server1.class", "Server2.class", "Server3.class", "Server4.class"))
  expect_equal(rownames(res), c("ID", "Sex", "Age", "Weight"))
  expect_equal(res$Server4.class, c("integer", "factor", "integer", "character"))
})

test_that("ds.wrapper errors when ds_function is given as a function object rather than a string", {
  expect_error(ds.wrapper(df = "D", ds_function = ds.class, datasources = conns[1]),
               "ds_function must be a single string, e.g. 'ds.class'", fixed = TRUE)
})
