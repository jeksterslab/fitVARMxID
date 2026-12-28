#' Check that the Initial Condition is Not Estimated
#'
#' One series has one first observation,
#' which does not identify an initial condition:
#' `initial = "free"` and the blocks `init_mean` and `init_cov`
#' in `free`, `lbound`, `ubound`, and `equal` are errors.
#'
#' @param initial Character vector. `initial` of [FitVARMxID()],
#'   before it is matched (`NULL`: not checked).
#' @param lists Named list of `free`, `lbound`, `ubound`, and `equal`
#'   of [FitVARMxID()] (`NULL`: not checked).
#'
#' @return Returns `TRUE` invisibly, or stops with an error.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.CheckFitVARMxIDInitial <- function(initial = NULL,
                                    lists = NULL) {
  reason <- paste0(
    "one series does not identify an initial condition ",
    "(it has one first observation). ",
    "Use `initial = \"diffuse\"` so that the initial condition ",
    "does not inform the fit, or `initial = \"values\"` ",
    "with `values$init_mean` and `values$init_cov` to fix it."
  )
  if (identical(x = initial, y = "free")) {
    stop(
      "`initial = \"free\"` was removed: ",
      reason,
      call. = FALSE
    )
  }
  for (i in names(x = lists)) {
    bad <- intersect(
      x = names(x = lists[[i]]),
      y = c("init_mean", "init_cov")
    )
    if (length(x = bad) > 0) {
      stop(
        paste0("`", i, "$", bad, "`", collapse = ", "),
        ": the initial condition cannot be estimated, bounded, ",
        "or set equal: ",
        reason,
        call. = FALSE
      )
    }
  }
  invisible(x = TRUE)
}
