#' @title Share of missing values per variable and study
#' @description Computes, for every variable of a server-side data frame, the share of missing values in each study.
#' @details For each study, variable names are obtained from dsBaseClient::ds.colnames, the number of rows from dsBaseClient::ds.dim, and the count of missing values for every variable individually from dsBaseClient::ds.numNA (called once per variable, so runtime scales with the number of columns). Only these aggregate, non-disclosive results leave the servers; the shares themselves are computed locally on the client via simple division and rounding.
#' @param df A string naming the server-side data frame; defaults to "D".
#' @param datasources A list of DSConnection-class objects as created by DSI::datashield.login(); if NULL (the default), the existing connections are found with DSI::datashield.connections_find().
#' @param digits Number of decimal places the shares are rounded to; defaults to 3.
#' @return A data.frame with one row per variable (row names = variable names) and one column per study, holding the share of missing values between 0 and 1.
#' @examples
#' \dontrun{
#' require('DSI')
#' require('DSOpal')
#' require('dsSupportClient')
#' 
#' builder <- DSI::newDSLoginBuilder()
#' builder$append(server = "study1",
#'                url = "https://opal-demo.obiba.org/",
#'                user = "dsuser", password = "P@ssw0rd",
#'                table = "CNSIM.CNSIM1", driver = "OpalDriver")
#' builder$append(server = "study2",
#'                url = "https://opal-demo.obiba.org/",
#'                user = "dsuser", password = "P@ssw0rd",
#'                table = "CNSIM.CNSIM2", driver = "OpalDriver")
#' builder$append(server = "study3",
#'                url = "https://opal-demo.obiba.org/",
#'                user = "dsuser", password = "P@ssw0rd",
#'                table = "CNSIM.CNSIM3", driver = "OpalDriver")
#' logindata <- builder$build()
#' connections <- DSI::datashield.login(logins = logindata, assign = TRUE, symbol = "D")
#' 
#' ds.missingShare(df = "D", datasources = connections)
#' 
#' datashield.logout(connections)
#' }
#' @export
ds.missingShare <- function(df = "D", datasources = NULL, digits = 3) {

  if (is.null(datasources)) {
    datasources <- DSI::datashield.connections_find()
  }

  if (!(is.list(datasources) && all(unlist(lapply(datasources, function(d) methods::is(d, "DSConnection")))))) {
    stop("The 'datasources' were expected to be a list of DSConnection-class objects", call. = FALSE)
  }

  out <- NULL
  for (p in seq_along(datasources)) {
    study <- datasources[p]
    vars <- dsBaseClient::ds.colnames(df, datasources = study)[[1]]
    n_rows <- dsBaseClient::ds.dim(df, datasources = study)[[1]][2]
    shares <- vapply(vars, function(v) {
      dsBaseClient::ds.numNA(paste0(df, "$", v), datasources = study)[[1]] / n_rows
    }, numeric(1))
    col <- data.frame(round(shares, digits))
    names(col) <- study[[1]]@name
    out <- if (is.null(out)) col else cbind(out, col)
  }
  rownames(out) <- vars
  out
}
