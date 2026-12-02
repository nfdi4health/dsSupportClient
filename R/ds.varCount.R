#' @title Number of variables per study
#' @description Counts the columns of a server-side data frame in each study.
#' @details Calls dsBaseClient::ds.colnames once per study; only the column names leave the servers, and their number is counted on the client.
#' @param df A string naming the server-side data frame; defaults to "D".
#' @param datasources A list of DSConnection-class objects as created by DSI::datashield.login(); if NULL (the default), the existing connections are found with DSI::datashield.connections_find().
#' @return A named integer vector with one element per study (names = the studies' connection names): the number of columns of df there.
#' @export
ds.varCount <- function(df = "D", datasources = NULL) {

  if (is.null(datasources)) {
    datasources <- DSI::datashield.connections_find()
  }

  counts <- vapply(seq_along(datasources), function(p) {
    length(dsBaseClient::ds.colnames(df, datasources = datasource[p])[[1]])
  }, integer(1))

  names(counts) <- names(datasources)
  counts
}
