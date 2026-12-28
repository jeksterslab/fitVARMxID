# the condition number of a Hessian; unit: after scaling it to a unit
# diagonal. Inf if it is not positive definite, NA if there is none
ConditionNumber <- function(x,
                            unit) {
  out <- NA_real_
  if (is.matrix(x = x) && length(x = x) > 0 && all(is.finite(x = x))) {
    x <- 0.5 * (x + t(x = x))
    d <- diag(x = x)
    if (unit && all(d > 0)) {
      x <- x / sqrt(x = outer(X = d, Y = d))
    }
    eig <- eigen(x = x, symmetric = TRUE, only.values = TRUE)$values
    out <- if (min(eig) > 0 && all(d > 0)) {
      max(eig) / min(eig)
    } else {
      Inf
    }
  }
  out
}
