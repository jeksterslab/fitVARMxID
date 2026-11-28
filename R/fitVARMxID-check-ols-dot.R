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
    !is.null(free) && !all(as.logical(free))
  }
  Lower <- function(free) {
    # only the strictly lower triangle of psi_l_free is used
    if (is.null(free)) {
      FALSE
    } else {
      free <- as.matrix(free)
      if (all(dim(free) > 1L)) {
        !all(as.logical(free[lower.tri(free)]))
      } else {
        !all(as.logical(free))
      }
    }
  }
  bad <- c(
    "`ct = TRUE`" = isTRUE(ct),
    "`theta_fixed = FALSE`" = isFALSE(theta_fixed),
    "`theta_d_values` (nonzero measurement error)" = isTRUE(theta_fixed) &&
      !is.null(theta_d_values),
    "`nu_fixed = FALSE`" = isFALSE(nu_fixed),
    "`mu_free` with fixed elements" = isTRUE(center) && isFALSE(mu_fixed) &&
      Partly(mu_free),
    "`alpha_free` with fixed elements" = isFALSE(center) &&
      isFALSE(alpha_fixed) && Partly(alpha_free),
    "`psi_fixed = TRUE`" = isTRUE(psi_fixed),
    "`psi_d_free` with fixed elements" = Partly(psi_d_free),
    "`psi_l_free` with fixed elements" = Lower(psi_l_free),
    "`psi_d_equal = TRUE`" = isTRUE(psi_d_equal)
  )
  if (any(bad)) {
    stop(
      "`method = \"ols\"` does not support ",
      names(bad)[bad][1L],
      "; use `method = \"ml\"`."
    )
  }
  invisible(TRUE)
}
