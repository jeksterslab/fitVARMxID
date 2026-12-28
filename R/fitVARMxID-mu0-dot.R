.FitVARMxIDMu0 <- function(k,
                           statenames,
                           mu0_func,
                           mu0_values,
                           ct) {
  # x0
  # initial condition
  # mean: never estimated; a function of the parameters
  # (the stationary mean), or fixed at values (zero without them)
  if (isFALSE(x = is.null(x = mu0_values))) {
    mu0_func <- FALSE
  }
  if (isTRUE(x = mu0_func)) {
    mu0 <- .FitVARMxIDMu0Func(
      k = k,
      statenames = statenames,
      ct = ct
    )
  } else {
    if (is.null(x = mu0_values)) {
      mu0_values <- rep(
        x = 0,
        times = k
      )
    }
    mu0 <- .MxHelperFullFixed(
      m = k,
      n = 1,
      values = mu0_values,
      row = statenames,
      col = "mu0",
      name = "mu0"
    )
  }
  x0_mat <- list(
    x0_mat = OpenMx::mxAlgebraFromString(
      algString = "mu0",
      name = "x0",
      dimnames = list(
        statenames,
        "x0"
      )
    )
  )
  c(
    mu0,
    x0_mat
  )
}
