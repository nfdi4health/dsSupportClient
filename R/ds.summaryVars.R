#' @title Builds a per-study summary table for numeric variables
#' @description Computes summary statistics (via ds.summary and ds.var) for all numeric or integer variables of a server-side data.frame, separately for each connected study, and optionally saves each study's table to a CSV file.
#' @details ds.summaryVars inspects, for each connected study, the column names of the server-side data.frame named by df (via ds.colnames) and the class of each variable (via dsBaseClient::ds.class). For variables of class 'numeric' or 'integer' with at least one non-missing value, it calls dsBaseClient::ds.summary and dsBaseClient::ds.var to build a summary table augmented with the standard deviation, per study.
#' @param df A character string giving the name of a data.frame object on the server-side (as assigned via datashield.assign); defaults to "D".
#' @param datasources A list of \code{\link[DSI:DSConnection-class]{DSConnection-class}} objects obtained after login.
#' If the \code{datasources} argument is not specified the default set of connections will be
#' used: see \code{\link[DSI]{datashield.connections_default}}.
#' @param save Logical; if TRUE, the per-study summary table is additionally written to a CSV file named '<study>_summary.csv' in the folder given by path via utils::write.csv. Default is FALSE.
#' @param path A string giving the existing folder in which the CSV files are saved when save = TRUE; a relative path is taken relative to the current working directory (not the project root). Defaults to ".", the current working directory. The working directory itself is not changed.
#' @return A named list with one element per study (named after each DSConnection's name), each element a data.frame whose rows are the numeric/integer variables of df and whose columns are the summary statistics returned by ds.summary plus a computed Standard deviation column; nothing is aggregated or disclosed beyond these per-study, already disclosure-controlled server-side summaries.
#' @import methods
#' @importFrom utils write.csv
#' @examples
#' \dontrun{
#'
#' # Version 1.0
#' # Connecting to Opal Servers
#'
#' # loading necessary packages
#' require("DSI")
#' require("DSOpal")
#' require("dsBaseClient")
#' require("dsSupportClient")
#'
#' builder <- DSI::newDSLoginBuilder()
#' builder$append(server = "study1",
#'                url = "http://192.168.56.100:8080/",
#'                user = "administrator", password = "datashield_test&",
#'                table = "CNSIM.CNSIM1", driver = "OpalDriver")
#' builder$append(server = "study2",
#'                url = "http://192.168.56.100:8080/",
#'                user = "administrator", password = "datashield_test&",
#'                table = "CNSIM.CNSIM2", driver = "OpalDriver")
#' builder$append(server = "study3",
#'                url = "http://192.168.56.100:8080/",
#'                user = "administrator", password = "datashield_test&",
#'                table = "CNSIM.CNSIM3", driver = "OpalDriver")
#'
#' logindata <- builder$build()
#'
#' # Log onto the remote Opal training servers
#' connections <- DSI::datashield.login(logins = logindata, assign = TRUE, symbol = "D")
#'
#' # Retrieving information on variable classes in the specified data.frame
#' ds.summaryVars(df = "D", save = TRUE)
#'
#' # Clear the Datashield R sessions and logout
#' datashield.logout(connections)
#'
#' }
#' @export

ds.summaryVars <- function(df = "D", datasources = NULL, save = FALSE, path = ".") {


  if(is.null(datasources)){
    datasources <- DSI::datashield.connections_find()
  }


  if(!(is.list(datasources) && all(unlist(lapply(datasources, function(d) {methods::is(d,"DSConnection")}))))){
    stop("The 'datasources' were expected to be a list of DSConnection-class objects", call.=FALSE)
  }


  #Check whether object are present in all datasources: waiting for function to be exported in dsBaseClient, otherwise R CMD Check failure
  #defined <- dsBaseClient:::isDefined(datasources, df)



  summary <- list()

  for (p in 1:length(datasources)){


    y <- data.frame()
    study <- datasources[p]
    colNames <- ds.colnames(df,study)
    for (i in colNames[[1]]){

      variable <- paste0(df,"$",i)
      a <- dsBaseClient::ds.class(variable, study)

      if ((a == "numeric" || a == "integer") && dsBaseClient::ds.numNA(variable, study) < dsBaseClient::ds.length(variable, datasources=study)[[1]]){
        a <- unlist(dsBaseClient::ds.summary(variable, datasources=study))
        y[i, c(names(a),"Standard deviation")] <- c(a, sqrt(dsBaseClient::ds.var(variable, datasources=study)[["Variance.by.Study"]][1]))

      }
    }

    summary[[as.name(paste0(datasources[[p]]@name))]] <- y
    if (save == TRUE){
      fileName <- paste0(datasources[[p]]@name, "_summary.csv")
      utils::write.csv(as.matrix(y), file.path(path, fileName), row.names = TRUE)
      print(paste0("The summary file '", fileName, "' has been saved at ", normalizePath(path), "."))
    }
  }

  return(summary)
}
