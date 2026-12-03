#' Parameter Lookup of a FitVARMxID Fit
#'
#' The function returns, for each reported parameter of a fit
#' (the names of [coef()][coef.varmxid]),
#' its block and the observed variables it refers to.
#' Use it to join or relabel the output of
#' [coef()][coef.varmxid] and [vcov()][vcov.varmxid].
#'
#' @details
#' Parameter names stay Greek (`beta[1,2]`), as in the model.
#' For `effects`, `beta[i,j]` is row `i` (`to`, the variable at `t`)
#' and column `j` (`from`, the variable at `t - 1`);
#' in continuous time, the drift from `from` to `to`.
#' Vectors (`setpoint`, `intercept`, `obs_intercept`) have `to` only.
#' Covariances (`noise`, `error`) name the two variables;
#' they are symmetric, not directional.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param object Object of class `varmxid`.
#'
#' @return A data frame with one row per parameter and the columns
#'   `parameter`, `block`, `to`, and `from`.
#'
#' @examples
#' \donttest{
#' library(fitVARMxID)
#' data <- simStateSpace::SimSSMVARFixed(
#'   n = 2, time = 50, mu0 = c(0, 0), sigma0_l = diag(2),
#'   alpha = c(0, 0), beta = 0.3 * diag(2), psi_l = 0.3 * diag(2)
#' )
#' fit <- FitVARMxID(
#'   data = as.data.frame(data),
#'   observed = c("y1", "y2"),
#'   id = "id",
#'   control = FitVARMxIDControl(seed = 42, ncores = 1)
#' )
#' Parameters(fit)
#' }
#'
#' @family VAR Functions
#' @keywords fitVARMxID methods
#' @export
Parameters <- function(object) {
  stopifnot(
    inherits(
      x = object,
      what = "varmxid"
    )
  )
  .FitVARMxIDParameters(
    parnames = .FitVARMxIDParnames(
      object = object
    ),
    observed = object$args$observed
  )
}
