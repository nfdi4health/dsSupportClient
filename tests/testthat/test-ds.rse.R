test_that("ds.rse with an unsupported type returns NULL without computing anything", {
  expect_null(ds.rse(formula = "Weight~Age", data = "D", datasources = conns[1], type = "neither"))
})

test_that("ds.rse with type='combine' returns a single data.frame with an Nvalid column repeated for every coefficient", {
  expect_message(res_comb <- ds.rse(formula = "Weight~Age", data = "D", datasources = conns[1:3], type = "combine"),
                 "The entire analysis took")
  expect_s3_class(res_comb, "data.frame")
  expect_equal(dim(res_comb), c(2L, 7L))
  expect_equal(colnames(res_comb), c("Beta", "Robust SE", "Robust Z", "Robust P", "Robust LCI", "Robust UCI", "Nvalid"))
  expect_equal(rownames(res_comb), c("(Intercept)", "Age"))
  expect_equal(length(unique(res_comb$Nvalid)), 1L)
  expect_equal(res_comb[, "Robust Z"], res_comb[, "Beta"] / res_comb[, "Robust SE"])
  expect_equal(res_comb[, "Robust LCI"], res_comb[, "Beta"] - res_comb[, "Robust SE"] * qnorm(0.975))
  expect_equal(res_comb[, "Robust UCI"], res_comb[, "Beta"] + res_comb[, "Robust SE"] * qnorm(0.975))
})

test_that("ds.rse errors when the data.frame name does not exist on the server", {
  expect_error(ds.rse(formula = "Weight~Age", data = "NotThere", datasources = conns[1], type = "split"))
})

test_that("ds.rse with type='split' returns one named data.frame per study with the expected coefficient rows and columns", {
  res_split <- ds.rse(formula = "Weight~Age", data = "D", datasources = conns[1:2], type = "split")
  expect_type(res_split, "list")
  expect_equal(length(res_split), 2L)
  expect_equal(names(res_split), c("Server1", "Server2"))
  expect_s3_class(res_split[[1]], "data.frame")
  expect_equal(dim(res_split[[1]]), c(2L, 6L))
  expect_equal(colnames(res_split[[1]]), c("Beta", "Robust SE", "Robust Z", "Robust P", "Robust LCI", "Robust UCI"))
  expect_equal(rownames(res_split[[1]]), c("(Intercept)", "Age"))
  expect_equal(rownames(res_split[[2]]), c("(Intercept)", "Age"))
})

test_that("ds.rse with type='split' derives Z, P and the confidence limits from Beta and the robust SE", {
  res_split <- ds.rse(formula = "Weight~Age", data = "D", datasources = conns[3], type = "split")
  tab <- res_split[[1]]
  expect_equal(names(res_split), "Server3")
  expect_true(all(tab[, "Robust SE"] > 0))
  expect_equal(tab[, "Robust Z"], tab[, "Beta"] / tab[, "Robust SE"])
  expect_equal(tab[, "Robust P"], 2 * pnorm(q = abs(tab[, "Robust Z"]), lower.tail = FALSE))
  expect_equal(tab[, "Robust LCI"], tab[, "Beta"] - tab[, "Robust SE"] * qnorm(0.975))
  expect_equal(tab[, "Robust UCI"], tab[, "Beta"] + tab[, "Robust SE"] * qnorm(0.975))
})

test_that("ds.rse with type='split' returns Betas equal to the ds.glm coefficients of the same study", {
  mod <- ds.glm(formula = "Weight~Age", data = "D", family = "gaussian", datasources = conns[3])
  res_split <- ds.rse(formula = "Weight~Age", data = "D", datasources = conns[3], type = "split")
  expect_equal(res_split[[1]][, "Beta"], as.numeric(mod$coefficients[, 1]))
})

test_that("ds.rse with type='combine' returns Betas equal to the pooled ds.glm coefficients and Nvalid equal to the pooled Nvalid", {
  mod <- ds.glm(formula = "Weight~Age", data = "D", family = "gaussian", datasources = conns[1:3])
  expect_message(res_comb <- ds.rse(formula = "Weight~Age", data = "D", datasources = conns[1:3], type = "combine"),
                 "The entire analysis took")
  expect_equal(res_comb[, "Beta"], as.numeric(mod$coefficients[, 1]))
  expect_equal(unique(res_comb$Nvalid), mod$Nvalid)
  expect_true(all(res_comb[, "Robust SE"] > 0))
})

test_that("ds.rse with a factor covariate converts it and returns a row per dummy level in split mode", {
  res_split <- ds.rse(formula = "Weight~Age+Sex", data = "D", datasources = conns[3], type = "split")
  tab <- res_split[[1]]
  expect_equal(dim(tab), c(3L, 6L))
  expect_equal(rownames(tab), c("(Intercept)", "Age", "Sex1"))
  expect_true(all(tab[, "Robust SE"] > 0))
})

test_that("ds.rse with type='combine' and two covariates returns a 3-row table with Nvalid repeated for every coefficient", {
  expect_message(res_comb <- ds.rse(formula = "Weight~Age+Sex", data = "D", datasources = conns[3], type = "combine"),
                 "The entire analysis took")
  expect_equal(dim(res_comb), c(3L, 7L))
  expect_equal(rownames(res_comb), c("(Intercept)", "Age", "Sex1"))
  expect_equal(res_comb$Nvalid, rep(res_comb$Nvalid[1], 3L))
  expect_equal(res_comb[, "Robust Z"], res_comb[, "Beta"] / res_comb[, "Robust SE"])
})

test_that("ds.rse with type='split' errors when the formula references a variable that is not in the data frame", {
  expect_error(ds.rse(formula = "Weight~NotAVariable", data = "D", datasources = conns[1], type = "split"))
})
