test_that("ds.missingShare errors when datasources is not a list of DSConnection objects", {
  expect_error(ds.missingShare(df = "D", datasources = "Server1"),
               "The 'datasources' were expected to be a list of DSConnection-class objects", fixed = TRUE)
})

test_that("ds.missingShare errors when the data.frame name does not exist on the server", {
  expect_error(ds.missingShare(df = "NotThere", datasources = conns[1]))
})
