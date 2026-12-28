.FitVARMxIDVarBounds <- function(lbound,
                                 ubound,
                                 name) {
  # the bounds of the diagonal parameters (softplus scale) of a free
  # covariance block; the defaults where none is given (NULL or NA).
  # The upper bounds come from .FitVARMxIDBlocks() (100 times the
  # variance of the variable; a bound of the user is checked there);
  # 100 is the default without units (`method = "ols"`)
  if (is.null(x = lbound)) {
    lbound <- -30
  }
  if (is.null(x = ubound)) {
    ubound <- 100
  }
  block <- switch(
    EXPR = name,
    psi = "noise",
    theta = "error",
    name
  )
  if (any(lbound <= -700, na.rm = TRUE)) {
    stop(
      "`lbound$",
      block,
      "` is too close to zero."
    )
  }
  lbound[is.na(x = lbound)] <- -30
  ubound[is.na(x = ubound)] <- 100
  list(
    lbound = lbound,
    ubound = ubound
  )
}
