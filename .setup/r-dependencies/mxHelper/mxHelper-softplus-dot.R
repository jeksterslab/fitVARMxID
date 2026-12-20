#' Softplus (Internal)
#'
#' Computes the softplus
#' \eqn{\log \left( 1 + \exp \left( x \right) \right)}
#' elementwise, in a form that does not overflow:
#' \eqn{\max \left( x, 0 \right) +
#' \log \left( 1 + \exp \left( - \left| x \right| \right)
#' \right)}.
#' No input checks: see `MxHelperSoftplus()`.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param x Numeric vector or matrix.
#'
#' @return Returns a numeric vector or matrix of the shape of `x`,
#'   with positive elements.
#'
#' @examples
#' .MxHelperSoftplus(
#'   x = c(-1, 0, 1)
#' )
#'
#' @family Covariance Matrix Functions
#' @keywords mxHelper internal
#' @noRd
.MxHelperSoftplus <- function(x) {
  pmax(x, 0) + log1p(x = exp(x = -abs(x = x)))
}
