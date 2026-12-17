.FitVARMxIDCheckOLS <- function(ct,
                                center,
                                mu_fixed,
                                mu_free,
                                alpha_fixed,
                                alpha_free,
                                psi_fixed,
                                psi_d_free,
                                psi_d_equal,
                                psi_l_free,
                                nu_fixed,
                                theta_fixed,
                                theta_d_values) {
  # options method = "ols" supports; stop naming the first that is not
  Partly <- function(free) {
    !is.null(x = free) && !all(as.logical(x = free))
  }
  Lower <- function(free) {
    # only the strictly lower triangle of psi_l_free is used
    if (is.null(x = free)) {
      FALSE
    } else {
      free <- as.matrix(x = free)
      if (all(dim(x = free) > 1L)) {
        !all(as.logical(x = free[lower.tri(x = free)]))
      } else {
        !all(as.logical(x = free))
      }
    }
  }
  bad <- c(
    "`ct = TRUE`" = isTRUE(x = ct),
    "a free `error`" = isFALSE(x = theta_fixed),
    "`values$error` (nonzero measurement error)" = isTRUE(x = theta_fixed) &&
      !is.null(x = theta_d_values),
    "a free `obs_intercept`" = isFALSE(x = nu_fixed),
    "`free$setpoint` with fixed elements" = isTRUE(x = center) &&
      isFALSE(x = mu_fixed) && Partly(mu_free),
    "`free$intercept` with fixed elements" = isFALSE(x = center) &&
      isFALSE(x = alpha_fixed) && Partly(alpha_free),
    "a fixed `noise`" = isTRUE(x = psi_fixed),
    "`free$noise` with fixed variances" = Partly(psi_d_free),
    "`free$noise` with fixed covariances" = Lower(psi_l_free),
    "`equal$noise`" = isTRUE(x = psi_d_equal)
  )
  if (any(bad)) {
    stop(
      "`method = \"ols\"` does not support ",
      names(x = bad)[bad][1L],
      "; use `method = \"ml\"`."
    )
  }
  invisible(x = TRUE)
}
