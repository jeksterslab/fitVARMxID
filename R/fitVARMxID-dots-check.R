#' Check the Arguments Caught in `...`
#'
#' The arguments removed in fitVARMxID 1.1.1 are an error
#' that names the replacement of each;
#' any other argument in `...` is an error too,
#' so that a removed or misspelled argument is never ignored.
#'
#' @param dots List. The arguments caught in `...`.
#' @param removed Named character vector.
#'   The replacement of each removed argument, named by the argument.
#'
#' @return Returns `TRUE` invisibly, or stops with an error.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.CheckFitVARMxIDDots <- function(dots,
                                 removed) {
  if (length(x = dots) > 0) {
    given <- names(x = dots)
    if (is.null(x = given) || any(given == "")) {
      stop(
        "Unnamed arguments in `...`: every argument must be named.",
        call. = FALSE
      )
    }
    old <- intersect(x = given, y = names(x = removed))
    if (length(x = old) > 0) {
      stop(
        paste0(
          "`",
          old,
          "` was removed in fitVARMxID 1.1.1: use ",
          removed[old],
          ".",
          collapse = "\n"
        ),
        call. = FALSE
      )
    }
    stop(
      paste0(
        "Unused arguments: ",
        paste0("`", given, "`", collapse = ", "),
        "."
      ),
      call. = FALSE
    )
  }
  invisible(x = TRUE)
}
