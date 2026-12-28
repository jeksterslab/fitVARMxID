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
  # and `effects` block replaced by the HC3-type sandwich
  # (with `bias = TRUE`, that of the corrected `effects`);
  # `bias`: the bias of the least squares `effects` estimate
  # (Nicholls and Pope 1988; Pope 1990), evaluated at the estimate,
  # or NA when the estimate is not stable.
  # `vcov` and the output are in the units of the data,
  # the data and the values of `model` in internal units
  factor <- .FitVARMxIDScaleModel(model = model)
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
  # without enough complete pairs, or with a pair of leverage 1
  # (HC3 divides by 1 - leverage): NA for the intercept (or setpoint)
  # and `effects` block, no bias
  out <- list(
    small = if (isTRUE(x = small)) {
      .FitVARMxIDSmallNA(
        vcov = vcov
      )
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
    if (isTRUE(x = small) && all(h < 1 - 1e-8)) {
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
      if (
        isTRUE(x = bias) &&
          .FitVARMxIDBetaIsStable(beta = beta, ct = FALSE)
      ) {
        # the covariance of the corrected `effects`
        idx <- k + seq_len(length.out = k * k)
        jac <- diag(x = k + k * k)
        jac[idx, idx] <- jac[idx, idx] - .FitVARMxIDBiasJacobian(
          beta = beta,
          psi = psi,
          n = n
        )
        cov_theta <- jac %*% cov_theta %*% t(x = jac)
      }
      keep <- names_theta %in% rownames(x = vcov)
      cov_theta <- cov_theta[keep, keep, drop = FALSE]
      names_theta <- names_theta[keep]
      if (!is.null(x = factor)) {
        cov_theta <- cov_theta * outer(
          X = factor[names_theta],
          Y = factor[names_theta]
        )
      }
      out$small <- vcov
      out$small[names_theta, ] <- 0
      out$small[, names_theta] <- 0
      out$small[names_theta, names_theta] <- cov_theta
    }
    if (isTRUE(x = bias)) {
      if (.FitVARMxIDBetaIsStable(beta = beta, ct = FALSE)) {
        out$bias <- .FitVARMxIDBiasBeta(
          beta = beta,
          psi = psi,
          n = n
        )
        if (!is.null(x = factor)) {
          out$bias <- out$bias * matrix(
            data = factor[
              paste0(
                "beta[",
                rep(x = seq_len(length.out = k), times = k),
                ",",
                rep(x = seq_len(length.out = k), each = k),
                "]"
              )
            ],
            nrow = k
          )
        }
      }
    }
  }
  out
}
