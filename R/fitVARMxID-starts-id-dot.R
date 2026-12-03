.FitVARMxIDStartsID <- function(y,
                                time,
                                ct,
                                theta) {
  # data-based starting values for one id
  # on the natural scale (beta, mu, alpha, psi, theta);
  # NULL when the id has too few complete pairs
  # (the caller then keeps the default starts)
  y <- as.matrix(x = y)
  k <- ncol(x = y)
  out <- NULL
  pairs <- NULL
  if (nrow(x = y) >= 3L) {
    pairs <- .FitVARMxIDPairs(
      y = y
    )
  }
  usable <- !is.null(x = pairs)
  if (usable) {
    mu <- colMeans(
      x = y,
      na.rm = TRUE
    )
    usable <- all(is.finite(x = mu))
  }
  if (usable) {
    beta <- pairs$beta
    psi <- pairs$psi
    theta_values <- NULL
    if (isTRUE(x = theta)) {
      # corrected Yule-Walker under measurement error
      yw <- .FitVARMxIDStartsYW(
        y = y,
        mu = mu
      )
      if (is.null(x = yw)) {
        g0 <- stats::cov(
          x = y,
          use = "pairwise.complete.obs"
        )
        theta_values <- 0.1 * diag(x = g0)
        if (any(!is.finite(x = theta_values)) || any(theta_values <= 0)) {
          theta_values <- rep(
            x = 0.1,
            times = k
          )
        }
      } else {
        beta <- yw$beta
        psi <- yw$psi
        theta_values <- yw$theta
      }
    }
    # stable starts
    beta <- simStateSpace::ProjectToStability(
      x = beta
    )
    psi <- .FitVARMxIDFloorPD(
      x = psi
    )
    usable <- !is.null(x = psi)
  }
  if (usable && isTRUE(x = ct)) {
    delta_t <- mean(x = diff(x = time)[pairs$ok])
    usable <- is.finite(x = delta_t) && delta_t > 0
    if (usable) {
      beta <- .FitVARMxIDStartsDrift(
        beta = beta,
        delta_t = delta_t
      )
      # first order; a start only
      psi <- psi / delta_t
      alpha <- -1 * c(beta %*% mu)
    }
  } else if (usable) {
    alpha <- c((diag(x = k) - beta) %*% mu)
  }
  if (usable) {
    out <- list(
      beta = beta,
      mu = mu,
      alpha = alpha,
      psi = psi,
      theta = theta_values
    )
  }
  out
}
