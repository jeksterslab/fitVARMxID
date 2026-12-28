#' Equal Free Elements of a Column of D (Internal)
#'
#' Gives the free elements of a column vector one label
#' (`<column_name>_eq`), one starting value, and one pair of bounds.
#' The bounds are the intersection of the bounds of the free elements:
#' the largest lower bound and the smallest upper bound.
#' The starting value is that of the first free element, moved to the
#' nearest bound when it lies outside them.
#' Fixed elements are not changed and give no bound.
#' For `.MxHelperSigmaDiagFromLDLMxMatrix()` and
#' `.MxHelperSigmaFromLDLMxMatrix()`.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param mat OpenMx matrix (`MxMatrix`) with one column.
#' @param column_name Character string.
#'   Name of the column vector.
#'
#' @return Returns `mat` with equal free elements.
#'   Stops with an error when the bounds leave no value.
#'
#' @examples
#' .MxHelperEqualColumn(
#'   mat = OpenMx::mxMatrix(
#'     type = "Full",
#'     nrow = 2,
#'     ncol = 1,
#'     free = TRUE,
#'     values = 0,
#'     ubound = c(NA, 1),
#'     name = "sigma_d"
#'   ),
#'   column_name = "sigma_d"
#' )
#'
#' @family Covariance Matrix Functions
#' @keywords mxHelper internal
#' @noRd
.MxHelperEqualColumn <- function(mat,
                                 column_name) {
  free <- c(mat@free)
  if (any(free)) {
    p <- length(x = free)
    Column <- function(x) {
      matrix(
        data = x,
        nrow = p,
        ncol = 1
      )
    }
    Shared <- function(x,
                       fun) {
      # NA when no free element has a bound
      x <- x[free]
      x <- x[!is.na(x = x)]
      if (length(x = x) > 0) {
        fun(x)
      } else {
        NA_real_
      }
    }
    labels <- Column(x = mat@labels)
    values <- Column(x = mat@values)
    lbound <- Column(x = mat@lbound)
    ubound <- Column(x = mat@ubound)
    lower <- Shared(
      x = lbound,
      fun = max
    )
    upper <- Shared(
      x = ubound,
      fun = min
    )
    # OpenMx rejects equal bounds too
    if (isTRUE(x = lower >= upper)) {
      stop(
        paste0(
          "The bounds of the equal elements of `",
          column_name,
          "` leave no value: the largest lower bound is ",
          format(x = lower),
          " and the smallest upper bound is ",
          format(x = upper),
          "."
        ),
        call. = FALSE
      )
    }
    labels[free] <- paste0(
      column_name,
      "_eq"
    )
    values[free] <- min(
      max(values[free][1], lower, na.rm = TRUE),
      upper,
      na.rm = TRUE
    )
    lbound[free] <- lower
    ubound[free] <- upper
    mat@labels <- labels
    mat@values <- values
    mat@lbound <- lbound
    mat@ubound <- ubound
  }
  mat
}
