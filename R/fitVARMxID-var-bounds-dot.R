.FitVARMxIDVarBounds <- function(lbound,
                                 ubound,
                                 name) {
  # the bounds of the diagonal parameters (softplus scale) of a free
  # covariance block; the defaults where none is given (NULL or NA)
  if (is.null(x = lbound)) {
    lbound <- -30
  }
  if (is.null(x = ubound)) {
    ubound <- 650
  }
  if (any(lbound <= -700, na.rm = TRUE)) {
    stop(
      "`",
      name,
      "_d_lbound` <= -700."
    )
  }
  if (any(ubound >= 700, na.rm = TRUE)) {
    stop(
      "`",
      name,
      "_d_ubound` >= 700."
    )
  }
  lbound[is.na(x = lbound)] <- -30
  ubound[is.na(x = ubound)] <- 650
  list(
    lbound = lbound,
    ubound = ubound
  )
}
