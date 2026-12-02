#' @title Log out of all studies after confirming
#' @description Logs out of the given DataSHIELD connections; in an interactive session it asks first.
#' @param datasources A list of DSConnection-class objects; if NULL (the default), the existing connections are found with DSI::datashield.connections_find().
#' @param save Logical; passed to DSI::datashield.logout() to keep the server-side workspaces. Defaults to FALSE.
#' @return TRUE invisibly if the connections were closed, FALSE invisibly if the user declined.
#' @export
ds.logoutConfirm <- function(datasources = NULL, save = FALSE) {

  if (is.null(datasources)) {
    datasources <- DSI::datashield.connections_find()
  }

  if (interactive()) {
    answer <- readline(paste0("Log out of ", length(datasources), " studies? [y/N] "))
    if (!tolower(trimws(answer)) %in% c("y", "yes")) {
      message("Still logged in.")
      return(invisible(FALSE))
    }
  }

  DSI::datashield.logout(datasources, save = save)
  invisible(TRUE)
}
