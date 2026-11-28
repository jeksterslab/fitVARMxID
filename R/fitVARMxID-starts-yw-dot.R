.FitVARMxIDStartsYW <- function(y,
                                mu) {
  # corrected Yule-Walker starts under measurement error:
  # G(h) = beta^h Gamma(0) for h >= 1 and G(0) = Gamma(0) + theta,
  # so beta = G(2) G(1)^{-1}, theta = diag(G(0) - beta^{-1} G(1)),
  # and psi = Gamma(0) - beta Gamma(0) beta';
  # NULL when G(1) or beta is near singular or beta is not stable
  y <- sweep(
    x = as.matrix(y),
    MARGIN = 2L,
    STATS = mu
  )
  k <- ncol(y)
  n <- nrow(y)
  if (n < k + 4L) {
    # nolint start
    return(NULL)
    # nolint end
  }
  autocov <- function(h) {
    a <- y[(1L + h):n, , drop = FALSE]
    b <- y[1L:(n - h), , drop = FALSE]
    ok <- stats::complete.cases(a) & stats::complete.cases(b)
    if (sum(ok) < k + 2L) {
      # nolint start
      return(NULL)
      # nolint end
    }
    crossprod(
      a[ok, , drop = FALSE],
      b[ok, , drop = FALSE]
    ) / sum(ok)
  }
  g0 <- autocov(0L)
  g1 <- autocov(1L)
  g2 <- autocov(2L)
  if (is.null(g0) || is.null(g1) || is.null(g2)) {
    # nolint start
    return(NULL)
    # nolint end
  }
  g0 <- 0.5 * (g0 + t(g0))
  if (rcond(g1) < 1e-8) {
    # nolint start
    return(NULL)
    # nolint end
  }
  beta <- g2 %*% solve(g1)
  if (
    any(!is.finite(beta)) ||
      rcond(beta) < 1e-8 ||
      max(Mod(eigen(beta, only.values = TRUE)$values)) >= 1
  ) {
    # nolint start
    return(NULL)
    # nolint end
  }
  theta <- diag(g0 - solve(beta) %*% g1)
  # inside (0, G(0)) on the diagonal
  theta <- pmin(
    pmax(theta, 1e-6 * max(diag(g0))),
    0.9 * diag(g0)
  )
  gamma0 <- g0 - diag(x = theta, nrow = k)
  psi <- gamma0 - beta %*% gamma0 %*% t(beta)
  psi <- .FitVARMxIDFloorPD(
    x = psi
  )
  if (is.null(psi) || any(!is.finite(theta))) {
    # nolint start
    return(NULL)
    # nolint end
  }
  list(
    beta = unname(beta),
    psi = psi,
    theta = unname(theta)
  )
}
