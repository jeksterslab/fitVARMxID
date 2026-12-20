.FitVARMxIDBiasBeta <- function(beta,
                                psi,
                                n) {
  # the first-order bias of the least squares estimate of `effects`
  # from `n` pairs (Nicholls and Pope 1988; Pope 1990); `beta` is stable
  k <- nrow(x = beta)
  gamma0 <- matrix(
    data = solve(
      a = diag(x = k * k) - kronecker(X = beta, Y = beta),
      b = c(psi)
    ),
    nrow = k,
    ncol = k
  )
  bt <- t(x = beta)
  iden <- diag(x = k)
  acc <- solve(a = iden - bt) + bt %*% solve(a = iden - bt %*% bt)
  for (l in eigen(x = bt, only.values = TRUE)$values) {
    acc <- acc + l * solve(a = iden - l * bt)
  }
  Re(z = -(1 / (n + 1)) * psi %*% acc %*% solve(a = gamma0))
}
