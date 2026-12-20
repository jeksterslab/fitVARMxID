# dt-panel: n people with their own parameters, so that a result given to
# the wrong person shows
People <- function(n) {
  lapply(
    X = seq_len(length.out = n),
    FUN = function(i) {
      beta <- matrix(
        data = c(0.2 + 0.025 * i, 0.1, -0.1, 0.6 - 0.015 * i),
        nrow = 2L
      )
      mu <- c(i, -i)
      list(
        mu = mu,
        alpha = c((diag(x = 2L) - beta) %*% mu),
        beta = beta,
        psi = (0.5 + 0.1 * i) * matrix(data = c(1, 0.3, 0.3, 1), nrow = 2L),
        theta = 0 * diag(x = 2L)
      )
    }
  )
}
