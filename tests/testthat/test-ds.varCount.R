test_that("ds.varCount errors because it refers to the undefined object 'datasource' instead of 'datasources'", {
  expect_error(ds.varCount(df = "D", datasources = conns[1]),
               "datasource")
})

test_that("ds.varCount errors with the undefined 'datasource' object also when datasources is NULL and connections are found", {
  expect_error(ds.varCount(df = "D"), "datasource")
})
