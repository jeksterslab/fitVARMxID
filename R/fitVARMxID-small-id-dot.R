.FitVARMxIDSmallID <- function(model,
                               observed,
                               center,
                               vcov,
                               small,
                               bias) {
  # small-sample quantities of one id from the least squares regression
  # of y_t on (1, y_{t - 1}) over the complete pairs (DT, no measurement
  # error, `effects` and the intercept free as wholes):
  # `small`: the sampling covariance matrix `vcov` (all reported
  # parameters) with the intercept (or setpoint, by the delta method)
  # and `effects` block replaced by the HC3-type sandwich;
  # `bias`: the bias of the least squares `effects` estimate
  # (Nicholls and Pope 1988; Pope 1990), evaluated at the estimate,
  # or NA when the estimate is not stable
  k <- length(x = observed)
  y <- as.matrix(x = model$data$observed[, observed, drop = FALSE])
  y <- sweep(
    x = y,
    MARGIN = 2L,
    STATS = c(model$nu$values)
  )
  pairs <- .FitVARMxIDPairs(
    y = y
  )
  # without enough complete pairs: the model-based matrix, no bias
  out <- list(
    small = if (isTRUE(x = small)) {
      vcov
    },
    bias = if (isTRUE(x = bias)) {
      matrix(data = NA_real_, nrow = k, ncol = k)
    }
  )
  if (!is.null(x = pairs)) {
    x <- pairs$x
    e <- pairs$resid
    n <- nrow(x = e)
    p <- ncol(x = x)
    xx_inv <- solve(a = crossprod(x = x))
    h <- rowSums(x = (x %*% xx_inv) * x)
    beta <- pairs$beta
    psi <- crossprod(x = e) / (n - k - 1)
    if (isTRUE(x = small)) {
      # HC3: the residuals over 1 - h; cov(vec(coefs)), coefs p by k
      w <- e / (1 - h)
      cov_coefs <- matrix(data = 0, nrow = p * k, ncol = p * k)
      for (i in seq_len(length.out = k)) {
        for (j in seq_len(length.out = k)) {
          meat <- crossprod(x = x * (w[, i] * w[, j]), y = x)
          rows <- (i - 1) * p + seq_len(length.out = p)
          cols <- (j - 1) * p + seq_len(length.out = p)
          cov_coefs[rows, cols] <- xx_inv %*% meat %*% xx_inv
        }
      }
      # theta = (alpha, vec(beta)); beta[i, j] = coefs[1 + j, i]
      pos <- c(
        (seq_len(length.out = k) - 1) * p + 1,
        c(
          outer(
            X = seq_len(length.out = k),
            Y = seq_len(length.out = k),
            FUN = function(i, j) {
              (i - 1) * p + 1 + j
            }
          )
        )
      )
      cov_theta <- cov_coefs[pos, pos, drop = FALSE]
      if (isTRUE(x = center)) {
        # mu = solve(I - beta) alpha, by the delta method
        a_inv <- solve(a = diag(x = k) - beta)
        mu <- c(a_inv %*% pairs$alpha)
        jac <- diag(x = k + k * k)
        jac[seq_len(length.out = k), ] <- cbind(
          a_inv,
          kronecker(X = t(x = mu), Y = a_inv)
        )
        cov_theta <- jac %*% cov_theta %*% t(x = jac)
        int <- "mu"
      } else {
        int <- "alpha"
      }
      names_theta <- c(
        paste0(int, "[", seq_len(length.out = k), ",1]"),
        c(
          outer(
            X = seq_len(length.out = k),
            Y = seq_len(length.out = k),
            FUN = function(i, j) {
              paste0("beta[", i, ",", j, "]")
            }
          )
        )
      )
      keep <- names_theta %in% rownames(x = vcov)
      cov_theta <- cov_theta[keep, keep, drop = FALSE]
      names_theta <- names_theta[keep]
      out$small <- vcov
      out$small[names_theta, ] <- 0
      out$small[, names_theta] <- 0
      out$small[names_theta, names_theta] <- cov_theta
    }
    if (isTRUE(x = bias)) {
      radius <- max(Mod(z = eigen(x = beta, only.values = TRUE)$values))
      if (radius < 1) {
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
        out$bias <- Re(z = -(1 / (n + 1)) * psi %*% acc %*% solve(a = gamma0))
      }
    }
  }
  out
}
