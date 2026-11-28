.FitVARMxIDStartsDrift <- function(beta,
                                   delta_t) {
  # drift matrix start from a DT transition matrix
  # and the mean interval:
  # the matrix logarithm when beta is diagonalizable
  # with positive real eigenvalues, otherwise the Euler start;
  # then projected to Hurwitz
  k <- nrow(beta)
  eig <- eigen(
    x = beta
  )
  vectors <- eig$vectors
  values <- eig$values
  real <- all(abs(Im(values)) < 1e-8) && all(abs(Im(vectors)) < 1e-8)
  drift <- NULL
  if (real) {
    values <- Re(values)
    vectors <- Re(vectors)
    if (all(values > 1e-8) && rcond(vectors) > 1e-8) {
      drift <- vectors %*% (log(values) * solve(vectors)) / delta_t
    }
  }
  if (is.null(drift) || any(!is.finite(drift))) {
    drift <- (beta - diag(k)) / delta_t
  }
  drift <- simStateSpace::ProjectToHurwitz(
    x = drift
  )
  dimnames(drift) <- NULL
  drift
}
