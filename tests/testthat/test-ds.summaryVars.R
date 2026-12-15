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

test_that("ds.summaryVars returns one named element per connection when all four servers are passed", {
  res <- ds.summaryVars(df = "D", datasources = conns)
  expect_length(res, 4L)
  expect_named(res, c("Server1", "Server2", "Server3", "Server4"))
  expect_equal(rownames(res[["Server1"]]), c("ID", "Age", "Weight"))
  expect_equal(rownames(res[["Server2"]]), c("ID", "Age", "Weight"))
  expect_equal(rownames(res[["Server3"]]), c("ID", "Age", "Weight"))
  expect_equal(rownames(res[["Server4"]]), c("ID", "Age"))
})

test_that("ds.summaryVars returns a data.frame per study whose Weight row holds the sd matching ds.var on Study3", {
  res <- ds.summaryVars(df = "D", datasources = conns[3])
  expect_true(is.data.frame(res[[1]]))
  expect_equal(nrow(res[[1]]), 3L)
  expected_sd <- sqrt(ds.var("D$Weight", datasources = conns[3])[["Variance.by.Study"]][1])
  expect_equal(as.numeric(res[[1]]["Weight", "Standard deviation"]), as.numeric(expected_sd))
})

test_that("ds.summaryVars with save=FALSE writes no csv file and prints no message", {
  old_wd <- setwd(tempdir())
  on.exit(setwd(old_wd), add = TRUE)
  if (file.exists("Server2_summary.csv")) file.remove("Server2_summary.csv")
  expect_silent(res <- ds.summaryVars(df = "D", datasources = conns[2], save = FALSE))
  expect_false(file.exists("Server2_summary.csv"))
  expect_equal(rownames(res[[1]]), c("ID", "Age", "Weight"))
})

test_that("ds.summaryVars uses the connections found by DSI when datasources is NULL", {
  res <- ds.summaryVars(df = "D")
  expect_length(res, 4L)
  expect_named(res, c("Server1", "Server2", "Server3", "Server4"))
  expect_equal(nrow(res[["Server4"]]), 2L)
})

test_that("ds.summaryVars errors when datasources is a list containing a non-DSConnection element", {
  expect_error(ds.summaryVars(df = "D", datasources = list(conns[[1]], "Server2")),
               "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
})

test_that("ds.summaryVars returns the column names produced by ds.summary plus 'Standard deviation' for Study1", {
  res <- ds.summaryVars(df = "D", datasources = conns[1])[[1]]
  expected_cols <- c(names(unlist(ds.summary("D$ID", datasources = conns[1]))), "Standard deviation")
  expect_equal(colnames(res), expected_cols)
  expect_true("Standard deviation" %in% colnames(res))
  expect_equal(ncol(res), length(expected_cols))
})

test_that("ds.summaryVars Weight row of Study1 reports a sd equal to sqrt of ds.var on the same variable", {
  res <- ds.summaryVars(df = "D", datasources = conns[1])[[1]]
  expected_sd <- sqrt(ds.var("D$Weight", datasources = conns[1])[["Variance.by.Study"]][1])
  expect_equal(as.numeric(res["Weight", "Standard deviation"]), as.numeric(expected_sd))
  expect_equal(as.numeric(res["Age", "Standard deviation"]),
               as.numeric(sqrt(ds.var("D$Age", datasources = conns[1])[["Variance.by.Study"]][1])))
})

test_that("ds.summaryVars result for a single server is a list of length one named after that server", {
  res <- ds.summaryVars(df = "D", datasources = conns[2])
  expect_type(res, "list")
  expect_length(res, 1L)
  expect_named(res, "Server2")
  expect_equal(nrow(res[[1]]), 3L)
})

test_that("ds.summaryVars keeps the servers in the order of the datasources given", {
  res <- ds.summaryVars(df = "D", datasources = conns[c(3, 1)])
  expect_named(res, c("Server3", "Server1"))
  expect_equal(rownames(res[[1]]), c("ID", "Age", "Weight"))
  expect_equal(rownames(res[[2]]), c("ID", "Age", "Weight"))
})

test_that("ds.summaryVars with save=TRUE writes a csv per server for two servers at once", {
  old_wd <- setwd(tempdir())
  on.exit(setwd(old_wd), add = TRUE)
  if (file.exists("Server3_summary.csv")) file.remove("Server3_summary.csv")
  if (file.exists("Server4_summary.csv")) file.remove("Server4_summary.csv")
  expect_output(res <- ds.summaryVars(df = "D", datasources = conns[3:4], save = TRUE),
                "Server4_summary.csv")
  expect_true(file.exists("Server3_summary.csv"))
  expect_true(file.exists("Server4_summary.csv"))
  written4 <- read.csv("Server4_summary.csv", row.names = 1, check.names = FALSE)
  expect_equal(rownames(written4), c("ID", "Age"))
  expect_equal(nrow(written4), 2L)
  file.remove("Server3_summary.csv")
  file.remove("Server4_summary.csv")
})
