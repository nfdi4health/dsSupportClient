#' @title Summarise a variable-level DataSHIELD function across variables
#' @description Runs a variable-level DataSHIELD aggregate function (e.g. ds.class, ds.numNA) over every column of a server-side data.frame and collates the results into one table.
#' @details The function retrieves the column names of the server-side data.frame via dsBaseClient::ds.colnames for each connected study, then calls the supplied ds_function once per variable per study, building one data.frame of results per study. These per-study tables are then combined by row name using dplyr::full_join inside purrr::reduce. There is no single fixed server function called: ds.wrapper dispatches whichever DataSHIELD client aggregate function is passed via ds_function, and that function issues its own server-side call(s).
#' @param df String naming the server-side data.frame to summarise (must exist on each connected server); defaults to "D".
#' @param ds_function String naming the DataSHIELD client aggregate function to apply to each variable of df (e.g. "ds.class", "ds.numNA"); must be a single character string that resolves to an existing function via exists()/get(), and its second dot-separated token (e.g. "class") is used to build result column names and the output CSV file name.
#' @param datasources A list of DSConnection-class objects obtained after login. If not specified, the default set of connections is used, as returned by datashield.connections_find.
#' @param save Logical; if TRUE the resulting summary table is written to a CSV file in the folder given by path. Defaults to FALSE.
#' @param path A string giving the existing folder in which the CSV file is saved when save = TRUE; a relative path is taken relative to the current working directory (not the project root). Defaults to ".", the current working directory. The working directory itself is not changed.
#' @return Returns a data.frame to the caller, with one row per variable in df (row names set to variable names) and one column per connected study (named "<study name>.<function suffix>"), holding the per-variable, per-study output of ds_function; if save = TRUE this same table is also written as a CSV file named "<ds_function>_overview.csv" in the folder given by path as a side effect. Because the table only assembles values already returned by the (disclosure-controlled) ds_function calls, ds.wrapper itself performs no additional disclosure filtering.
#' @import dplyr
#' @import purrr
#' @importFrom utils write.csv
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
#' ds.wrapper(df = "D", ds_function = "ds.class")
#' 
#' ds.wrapper(df = "D", ds_function = "ds.numNA")
#'
#' datashield.logout(connections)
#' }
#' @export


ds.wrapper <- function(df = "D", ds_function = NULL, datasources = NULL, save = FALSE, path = ".") {


  if(is.null(datasources)){
    datasources <- DSI::datashield.connections_find()
  }


  if(!(is.list(datasources) && all(unlist(lapply(datasources, function(d) {methods::is(d,"DSConnection")}))))){
    stop("The 'datasources' were expected to be a list of DSConnection-class objects", call.=FALSE)
  }


  if(is.null(ds_function)){
    stop("You need to specify an aggregate DataSHIELD function.")
  }


  if (!is.character(ds_function) || length(ds_function) != 1) {
    stop("ds_function must be a single string, e.g. 'ds.class'")
  }

  if (!exists(ds_function, mode = "function")) {
    stop(paste0("Function '", ds_function, "' not found"))
  }

  ds_fun_name <- ds_function
  ds_function <- get(ds_function, mode = "function")

  #Check whether object are present in all datasources: waiting for function to be exported in dsBaseClient, otherwise R CMD Check failure

  #defined <- dsBaseClient:::isDefined(datasources, df)


  summary <- data.frame()
  join    <- list()

  for (p in 1:length(datasources)){

    colNames <- paste0(datasources[[p]]@name,".",(strsplit(ds_fun_name, ".",fixed =TRUE))[[1]][2])


    y <- data.frame()


    for(i in dsBaseClient::ds.colnames(df,datasources = datasources[p])[[1]]) {

      variable <- paste0(df,"$",i)
      y[i,colNames] <- ds_function(variable, datasources= datasources[p])[1]


    }
    y$rn <- rownames(y)
    join[[p]] <- y

  }


  summary <- purrr::reduce(join, full_join, by = "rn")


  rownames(summary) <- summary$rn
  summary$rn <- NULL


  if (save == TRUE){
    fileName <- paste0(ds_fun_name, "_overview.csv")
    utils::write.csv(summary, file = file.path(path, fileName), row.names = TRUE)
    print(paste0("The overview file '", fileName, "' has been saved at ", normalizePath(path), "."))
  }

  return(summary)
}

