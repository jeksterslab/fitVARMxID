.FitVARMxIDBiasJacobian <- function(beta,
                                    psi,
                                    n) {
  # the derivative of vec(bias) with respect to vec(beta),
  # by central differences, with `psi` fixed;
  # for one variable it is -3 / (n + 1)
  h <- 1e-5
  vapply(
    X = seq_along(along.with = beta),
    FUN = function(j) {
      up <- beta
      down <- beta
      up[j] <- up[j] + h
      down[j] <- down[j] - h
      c(
        .FitVARMxIDBiasBeta(beta = up, psi = psi, n = n) -
          .FitVARMxIDBiasBeta(beta = down, psi = psi, n = n)
      ) / (2 * h)
    },
    FUN.VALUE = numeric(length = length(x = beta))
  )
}
