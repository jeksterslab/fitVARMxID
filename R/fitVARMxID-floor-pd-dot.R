.FitVARMxIDFloorPD <- function(x,
                               rel = 1e-6) {
  # symmetric positive definite version of x:
  # eigenvalues floored at rel times the largest;
  # NULL when x is not finite or has no positive eigenvalue
  x <- as.matrix(x)
  if (any(!is.finite(x))) {
    # nolint start
    return(NULL)
    # nolint end
  }
  x <- 0.5 * (x + t(x))
  eig <- eigen(
    x = x,
    symmetric = TRUE
  )
  top <- max(eig$values)
  if (!is.finite(top) || top <= 0) {
    # nolint start
    return(NULL)
    # nolint end
  }
  values <- pmax(eig$values, rel * top)
  out <- eig$vectors %*% (values * t(eig$vectors))
  out <- 0.5 * (out + t(out))
  dimnames(out) <- NULL
  out
}
