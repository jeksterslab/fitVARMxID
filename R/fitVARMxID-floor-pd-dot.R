.FitVARMxIDFloorPD <- function(x,
                               rel = 1e-6) {
  # symmetric positive definite version of x:
  # eigenvalues floored at rel times the largest;
  # NULL when x is not finite or has no positive eigenvalue
  x <- as.matrix(x = x)
  out <- NULL
  if (all(is.finite(x = x))) {
    x <- 0.5 * (x + t(x = x))
    eig <- eigen(
      x = x,
      symmetric = TRUE
    )
    top <- max(eig$values)
    if (is.finite(x = top) && top > 0) {
      values <- pmax(eig$values, rel * top)
      out <- eig$vectors %*% (values * t(x = eig$vectors))
      out <- 0.5 * (out + t(x = out))
      dimnames(x = out) <- NULL
    }
  }
  out
}
