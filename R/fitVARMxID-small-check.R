#' Check the Options of the Small-Sample Methods
#'
#' `se = "small"` and `bias_correct = TRUE` need a discrete-time model
#' without measurement error,
#' with `effects` and the intercept (or setpoint) free as wholes.
#'
#' @param internal List.
#'   The internal arguments of `.FitVARMxID()`.
#' @param ct Logical. Continuous time.
#' @param center Logical. See [FitVARMxID()].
#' @param what Character string. The option, for the message.
#'
#' @return Returns `TRUE` invisibly, or stops with an error.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.CheckFitVARMxIDSmall <- function(internal,
                                  ct,
                                  center,
                                  what) {
  Partly <- function(fixed,
                     free) {
    isTRUE(x = fixed) ||
      (!is.null(x = free) && !all(as.logical(x = free)))
  }
  intercept <- if (isTRUE(x = center)) {
    Partly(fixed = internal$mu_fixed, free = internal$mu_free)
  } else {
    Partly(fixed = internal$alpha_fixed, free = internal$alpha_free)
  }
  bad <- c(
    "continuous time" = isTRUE(x = ct),
    "measurement error" = isFALSE(x = internal$theta_fixed) ||
      !is.null(x = internal$theta_d_values),
    "a free `obs_intercept`" = isFALSE(x = internal$nu_fixed),
    "fixed elements of `effects`" = Partly(
      fixed = internal$beta_fixed,
      free = internal$beta_free
    ),
    "a fixed `setpoint` or `intercept`" = intercept
  )
  if (any(bad)) {
    stop(
      paste0(
        what,
        " needs a discrete-time model without measurement error, ",
        "with `effects` and the `setpoint` (or `intercept`) free; ",
        "not with ",
        paste0(names(x = bad)[bad], collapse = ", "),
        "."
      )
    )
  }
  invisible(x = TRUE)
}
