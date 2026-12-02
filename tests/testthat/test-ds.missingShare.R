test_that("ds.missingShare errors when datasources is not a list of DSConnection objects", {
  expect_error(ds.missingShare(df = "D", datasources = "Server1"),
               "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
})

test_that("ds.missingShare covers all four studies at once and reports no missing ID anywhere", {
  res <- ds.missingShare(df = "D", datasources = conns)
  expect_equal(dim(res), c(4L, 4L))
  expect_named(res, c("Server1", "Server2", "Server3", "Server4"))
  expect_equal(as.numeric(res["ID", ]), c(0, 0, 0, 0))
  expect_true(all(unlist(res) >= 0 & unlist(res) <= 1))
})

test_that("ds.missingShare errors when the data frame name does not exist on the server", {
  expect_error(ds.missingShare(df = "NotThere", datasources = conns[1]))
})

test_that("ds.missingShare errors on an empty list of datasources", {
  expect_error(ds.missingShare(df = "D", datasources = list()))
})
