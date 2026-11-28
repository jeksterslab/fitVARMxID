.FitVARMxIDPairs <- function(y) {
  # least squares regression of y_t on (1, y_{t - 1})
  # over the pairs of rows t and t - 1 complete on every variable;
  # conditional on the first observation this is Gaussian ML;
  # NULL with fewer than k + 2 pairs or a rank-deficient design
  y <- as.matrix(y)
  k <- ncol(y)
  n <- nrow(y)
  if (n < 2L) {
    # nolint start
    return(NULL)
    # nolint end
  }
  y1 <- y[-1L, , drop = FALSE]
  y0 <- y[-n, , drop = FALSE]
  ok <- stats::complete.cases(y1) & stats::complete.cases(y0)
  if (sum(ok) < k + 2L) {
    # nolint start
    return(NULL)
    # nolint end
  }
  y1 <- y1[ok, , drop = FALSE]
  y0 <- y0[ok, , drop = FALSE]
  x <- cbind(1, y0)
  qr_x <- qr(x)
  if (qr_x$rank < k + 1L) {
    # nolint start
    return(NULL)
    # nolint end
  }
  coefs <- qr.coef(
    qr = qr_x,
    y = y1
  )
  resid <- qr.resid(
    qr = qr_x,
    y = y1
  )
  psi <- crossprod(resid) / nrow(resid)
  psi <- 0.5 * (psi + t(psi))
  list(
    ok = ok,
    x = x,
    y1 = y1,
    qr = qr_x,
    resid = resid,
    alpha = unname(coefs[1L, ]),
    beta = unname(t(coefs[-1L, , drop = FALSE])),
    psi = unname(psi)
  )
}
