.FitVARMxIDStartsDrift <- function(beta,
                                   delta_t) {
  # drift matrix start from a DT transition matrix
  # and the mean interval:
  # the matrix logarithm when beta is diagonalizable
  # with positive real eigenvalues, otherwise the Euler start;
  # then projected to Hurwitz
  k <- nrow(x = beta)
  eig <- eigen(
    x = beta
  )
  vectors <- eig$vectors
  values <- eig$values
  real <- all(abs(x = Im(z = values)) < 1e-8) &&
    all(abs(x = Im(z = vectors)) < 1e-8)
  drift <- NULL
  if (real) {
    values <- Re(z = values)
    vectors <- Re(z = vectors)
    if (all(values > 1e-8) && rcond(x = vectors) > 1e-8) {
      drift <- vectors %*% (log(x = values) * solve(a = vectors)) / delta_t
    }
  }
  if (is.null(x = drift) || any(!is.finite(x = drift))) {
    drift <- (beta - diag(x = k)) / delta_t
  }
  drift <- simStateSpace::ProjectToHurwitz(
    x = drift
  )
  dimnames(x = drift) <- NULL
  drift
}
