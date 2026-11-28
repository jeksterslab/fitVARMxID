.FitVARMxIDStartsID <- function(y,
                                time,
                                ct,
                                theta) {
  # data-based starting values for one id
  # on the natural scale (beta, mu, alpha, psi, theta);
  # NULL when the id has too few complete pairs
  # (the caller then keeps the default starts)
  y <- as.matrix(y)
  k <- ncol(y)
  n <- nrow(y)
  if (n < 3L) {
    # nolint start
    return(NULL)
    # nolint end
  }
  pairs <- .FitVARMxIDPairs(
    y = y
  )
  if (is.null(pairs)) {
    # nolint start
    return(NULL)
    # nolint end
  }
  mu <- colMeans(
    x = y,
    na.rm = TRUE
  )
  if (any(!is.finite(mu))) {
    # nolint start
    return(NULL)
    # nolint end
  }
  beta <- pairs$beta
  psi <- pairs$psi
  theta_values <- NULL
  if (isTRUE(theta)) {
    # corrected Yule-Walker under measurement error
    yw <- .FitVARMxIDStartsYW(
      y = y,
      mu = mu
    )
    if (is.null(yw)) {
      g0 <- stats::cov(
        x = y,
        use = "pairwise.complete.obs"
      )
      theta_values <- 0.1 * diag(g0)
      if (any(!is.finite(theta_values)) || any(theta_values <= 0)) {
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
  if (is.null(psi)) {
    # nolint start
    return(NULL)
    # nolint end
  }
  if (isTRUE(ct)) {
    delta_t <- diff(time)[pairs$ok]
    delta_t <- mean(delta_t)
    if (!is.finite(delta_t) || delta_t <= 0) {
      # nolint start
      return(NULL)
      # nolint end
    }
    beta <- .FitVARMxIDStartsDrift(
      beta = beta,
      delta_t = delta_t
    )
    # first order; a start only
    psi <- psi / delta_t
    alpha <- -1 * c(beta %*% mu)
  } else {
    alpha <- c((diag(k) - beta) %*% mu)
  }
  list(
    beta = beta,
    mu = mu,
    alpha = alpha,
    psi = psi,
    theta = theta_values
  )
}
