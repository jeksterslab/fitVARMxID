#' Bounds of Variances on the Softplus Scale (Internal)
#'
#' Translates the lower or the upper bounds of the variances in
#' \eqn{\boldsymbol{D}} into bounds of the unconstrained diagonal
#' elements, for `d_lbound` and `d_ubound` of
#' `.MxHelperSigmaDiagFromLDLMxMatrix()` and
#' `.MxHelperSigmaFromLDLMxMatrix()`.
#' Their algebras add \eqn{10^{-8}} to the softplus, so a free
#' variance is always above \eqn{10^{-8}}: a bound at or below it is an
#' error, and \eqn{10^{-8}} is taken off the others, so that they hold
#' for the variance itself.
#' No input checks: see `MxHelperVarBound()`.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param p Positive integer.
#'   Number of variances.
#' @param val Numeric vector or matrix, or `NULL`.
#'   Bounds of the variances: a vector of length `p`, or a
#'   `p` by `p` matrix whose diagonal is used.
#'   A single value is recycled; `NULL` or `NA` means none.
#' @param free_val Logical vector or matrix, or `NULL`.
#'   Which variances are free, in the same forms as `val`.
#'   `NULL` means all.
#' @param arg Character string.
#'   Name of the bound, for the error message.
#'
#' @return Returns a numeric vector of length `p`, with `NA` where there is
#'   no bound and for fixed variances.
#'
#' @examples
#' .MxHelperVarBound(
#'   p = 2,
#'   val = c(NA, 0.1)
#' )
#'
#' @family Covariance Matrix Functions
#' @keywords mxHelper internal
#' @noRd
.MxHelperVarBound <- function(p,
                              val,
                              free_val = NULL,
                              arg = "val") {
  Diagonal <- function(x) {
    if (is.matrix(x = x) && all(dim(x = x) == p)) {
      x <- diag(x = x)
    }
    x <- c(x)
    if (length(x = x) == 1) {
      x <- rep(
        x = x,
        times = p
      )
    }
    stopifnot(
      length(x = x) == p
    )
    x
  }
  out <- rep(
    x = NA_real_,
    times = p
  )
  if (!is.null(x = val)) {
    val <- Diagonal(x = val)
    given <- !is.na(x = val)
    if (!is.null(x = free_val)) {
      given <- given & Diagonal(x = free_val)
    }
    low <- which(x = given & val <= 1e-8)
    if (length(x = low) > 0) {
      stop(
        paste0(
          "`",
          arg,
          "` must be greater than 1e-8 (element ",
          paste0(low, collapse = ", "),
          "): a free variance is always above 1e-8."
        ),
        call. = FALSE
      )
    }
    out[given] <- .MxHelperInvSoftplus(
      x = val[given] - 1e-8
    )
  }
  out
}
