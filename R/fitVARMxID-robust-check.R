#' Check for the Removed Robust Standard Errors
#'
#' @param se Character string. See [FitVARMxID()].
#'
#' @return Returns `TRUE` invisibly, or stops with an error.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.CheckFitVARMxIDRobust <- function(se) {
  if (identical(x = se, y = "robust")) {
    stop(
      "`se = \"robust\"` was removed in fitVARMxID 1.1.1 ",
      "(too small for a single series): ",
      "use `se = \"model\"` or `se = \"small\"`.",
      call. = FALSE
    )
  }
  invisible(x = TRUE)
}
