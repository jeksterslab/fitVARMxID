#' Check the Fixed Diagonal Elements of `effects`
#'
#' An element of the diagonal fixed with `free$effects` needs its value:
#' without one it would be fixed at a starting value.
#'
#' @param internal List. The internal arguments, from `.FitVARMxIDBlocks()`.
#' @param k Positive integer. Number of observed variables.
#'
#' @return `TRUE`, invisibly; an error otherwise.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.CheckFitVARMxIDFixedEffects <- function(internal,
                                         k) {
  free <- internal$beta_free
  values <- internal$beta_values
  missing_value <- if (is.list(x = values)) {
    any(vapply(X = values, FUN = is.null, FUN.VALUE = logical(length = 1)))
  } else {
    is.null(x = values)
  }
  if (!is.null(x = free) && any(free) && missing_value) {
    fixed <- which(x = !diag(x = matrix(data = free, nrow = k, ncol = k)))
    if (length(x = fixed) > 0) {
      stop(
        "`free$effects` fixes diagonal elements without a value (",
        paste0("[", fixed, ", ", fixed, "]", collapse = ", "),
        "): give the values in `values$effects`.",
        call. = FALSE
      )
    }
  }
  invisible(x = TRUE)
}
