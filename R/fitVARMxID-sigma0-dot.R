.FitVARMxIDSigma0 <- function(k,
                              statenames,
                              sigma0_func,
                              sigma0_d_values,
                              sigma0_l_values,
                              ct) {
  # P0
  # Initial condition covariance matrix: never estimated; a function of
  # the parameters (the stationary covariance matrix), or fixed at the
  # LDL form of its values
  if (isTRUE(x = sigma0_func)) {
    sigma0 <- .FitVARMxIDSigma0Func(
      k = k,
      statenames = statenames,
      ct = ct
    )
  } else {
    if (is.null(x = sigma0_d_values)) {
      stop(
        "Internal error: a fixed initial covariance matrix needs values."
      )
    }
    sigma0 <- .FitVARMxIDCov(
      k = k,
      row = statenames,
      name = "sigma0",
      type = NULL,
      diag = FALSE,
      fixed = TRUE,
      d_free = FALSE,
      d_values = sigma0_d_values,
      d_lbound = NULL,
      d_ubound = NULL,
      d_equal = FALSE,
      l_free = FALSE,
      l_values = sigma0_l_values,
      l_lbound = NULL,
      l_ubound = NULL
    )
  }
  p0_mat <- list(
    p0_mat = OpenMx::mxAlgebraFromString(
      algString = "sigma0",
      name = "P0",
      dimnames = list(
        statenames,
        statenames
      )
    )
  )
  c(
    sigma0,
    p0_mat
  )
}
