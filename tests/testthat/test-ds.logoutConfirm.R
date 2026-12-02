test_that("ds.logoutConfirm errors when datasources is not a list of DSConnection objects", {
  expect_error(ds.logoutConfirm(datasources = "Server1"))
})

test_that("ds.logoutConfirm leaves the other connections of a multi-study session usable", {
  logindata.two <- data.frame(server = c("ServerA", "ServerB"),
                              url = c("dslite.server", "dslite.server"),
                              user = "",
                              password = "",
                              table = c("Data1", "Data2"),
                              options = "",
                              driver = c("DSLiteDriver", "DSLiteDriver"))
  tmp.conns <- DSI::datashield.login(logindata.two, assign = TRUE, symbol = "D")
  expect_equal(length(tmp.conns), 2L)
  expect_true(ds.logoutConfirm(datasources = tmp.conns["ServerA"]))
  expect_equal(DSI::datashield.aggregate(tmp.conns["ServerB"], quote(dimDS("D")))[[1]], c(29, 4))
  expect_true(ds.logoutConfirm(datasources = tmp.conns["ServerB"]))
})
