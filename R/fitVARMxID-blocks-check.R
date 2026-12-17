#' Check the Lists by Block of FitVARMxID
#'
#' @inheritParams .FitVARMxIDBlocks
#'
#' @return Returns `TRUE` invisibly, or stops with an error.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.CheckFitVARMxIDBlocks <- function(center,
                                   error,
                                   initial,
                                   free,
                                   values,
                                   lbound,
                                   ubound,
                                   equal) {
  blocks <- c(
    "setpoint",
    "intercept",
    "effects",
    "noise",
    "obs_intercept",
    "error",
    "init_mean",
    "init_cov"
  )
  lists <- list(
    free = free,
    values = values,
    lbound = lbound,
    ubound = ubound,
    equal = equal
  )
  for (i in names(x = lists)) {
    x <- lists[[i]]
    if (!is.list(x = x) || (length(x = x) > 0 && is.null(x = names(x = x)))) {
      stop(
        paste0(
          "`",
          i,
          "` must be a named list, for example ",
          "`",
          i,
          " = list(effects = ...)`."
        )
      )
    }
    bad <- setdiff(x = names(x = x), y = blocks)
    if (length(x = bad) > 0) {
      stop(
        paste0(
          "Unknown block in `",
          i,
          "`: ",
          paste0("`", bad, "`", collapse = ", "),
          ". The blocks are ",
          paste0("`", blocks, "`", collapse = ", "),
          "."
        )
      )
    }
  }
  bad <- setdiff(x = names(x = equal), y = c("noise", "error", "init_cov"))
  if (length(x = bad) > 0) {
    stop(
      "`equal` takes the covariance blocks only: ",
      "`noise`, `error`, `init_cov`."
    )
  }
  used <- unique(
    x = unlist(
      x = lapply(
        X = lists,
        FUN = names
      )
    )
  )
  if (isTRUE(x = center) && "intercept" %in% used) {
    stop(
      "With `center = TRUE`, the mean block is `setpoint`, ",
      "not `intercept`."
    )
  }
  if (isFALSE(x = center) && "setpoint" %in% used) {
    stop(
      "With `center = FALSE`, the mean block is `intercept`, ",
      "not `setpoint`."
    )
  }
  if (identical(x = error, y = "none") && "error" %in% used) {
    stop(
      "`error = \"none\"` fixes the measurement error at zero: ",
      "use `error = \"diag\"` or `\"full\"` to set the `error` block."
    )
  }
  init <- intersect(x = used, y = c("init_mean", "init_cov"))
  if (initial %in% c("stationary", "diffuse") && length(x = init) > 0) {
    stop(
      paste0(
        "`initial = \"",
        initial,
        "\"` sets the initial condition: ",
        "use `initial = \"values\"` or `\"free\"` to set ",
        paste0("`", init, "`", collapse = ", "),
        "."
      )
    )
  }
  if (identical(x = initial, y = "values")) {
    if (is.null(x = values$init_cov)) {
      stop(
        "`initial = \"values\"` needs `values$init_cov`."
      )
    }
    if (!all(names(x = free) %in% setdiff(x = blocks, y = init))) {
      stop(
        "With `initial = \"values\"`, the initial condition is fixed: ",
        "use `initial = \"free\"` to estimate it."
      )
    }
  }
  invisible(x = TRUE)
}
