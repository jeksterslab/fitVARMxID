.FitVARMxIDStartsYW <- function(y,
                                mu) {
  # corrected Yule-Walker starts under measurement error:
  # G(h) = beta^h Gamma(0) for h >= 1 and G(0) = Gamma(0) + theta,
  # so beta = G(2) G(1)^{-1}, theta = diag(G(0) - beta^{-1} G(1)),
  # and psi = Gamma(0) - beta Gamma(0) beta';
  # NULL when G(1) or beta is near singular or beta is not stable
  y <- sweep(
    x = as.matrix(x = y),
    MARGIN = 2L,
    STATS = mu
  )
  k <- ncol(x = y)
  n <- nrow(x = y)
  out <- NULL
  autocov <- function(h) {
    a <- y[(1L + h):n, , drop = FALSE]
    b <- y[1L:(n - h), , drop = FALSE]
    ok <- stats::complete.cases(a) & stats::complete.cases(b)
    if (sum(ok) < k + 2L) {
      out <- NULL
    } else {
      out <- crossprod(
        x = a[ok, , drop = FALSE],
        y = b[ok, , drop = FALSE]
      ) / sum(ok)
    }
    out
  }
  usable <- n >= k + 4L
  if (usable) {
    g0 <- autocov(h = 0L)
    g1 <- autocov(h = 1L)
    g2 <- autocov(h = 2L)
    usable <- !(is.null(x = g0) || is.null(x = g1) || is.null(x = g2))
  }
  if (usable) {
    g0 <- 0.5 * (g0 + t(x = g0))
    usable <- rcond(x = g1) >= 1e-8
  }
  if (usable) {
    beta <- g2 %*% solve(a = g1)
    usable <- all(is.finite(x = beta)) &&
      rcond(x = beta) >= 1e-8 &&
      max(Mod(z = eigen(x = beta, only.values = TRUE)$values)) < 1
  }
  if (usable) {
    theta <- diag(x = g0 - solve(a = beta) %*% g1)
    # inside (0, G(0)) on the diagonal
    theta <- pmin(
      pmax(theta, 1e-6 * max(diag(x = g0))),
      0.9 * diag(x = g0)
    )
    gamma0 <- g0 - diag(x = theta, nrow = k)
    psi <- gamma0 - beta %*% gamma0 %*% t(x = beta)
    psi <- .FitVARMxIDFloorPD(
      x = psi
    )
    if (!is.null(x = psi) && all(is.finite(x = theta))) {
      out <- list(
        beta = unname(obj = beta),
        psi = psi,
        theta = unname(obj = theta)
      )
    }
  }
  out
}
