.FitVARMxIDOLS <- function(model,
                           observed,
                           center,
                           psi_diag,
                           parnames) {
  # method = "ols" for one id:
  # conditional (on the first observation) Gaussian ML in closed form,
  # by least squares, or by iterated feasible GLS
  # when elements of beta are fixed;
  # the intercept (alpha, or mu when center = TRUE) is free or fixed
  # as a whole; nu, beta fixed values, and fixed intercepts
  # come from the id's model.
  # Returns estimates and sampling covariance matrices
  # under the labels and order of `parnames` (as method = "ml").
  k <- length(observed)
  failed <- list(
    coef = stats::setNames(
      object = rep(x = NA_real_, times = length(parnames)),
      nm = parnames
    ),
    vcov = NULL,
    vcov_robust = NULL,
    m2ll = NA_real_,
    n = 0L,
    stable = NA,
    converged = FALSE
  )
  y <- as.matrix(
    model$data$observed[, observed, drop = FALSE]
  )
  y <- sweep(
    x = y,
    MARGIN = 2L,
    STATS = c(model$nu$values)
  )
  n_rows <- nrow(y)
  if (n_rows < 3L) {
    # nolint start
    return(failed)
    # nolint end
  }
  y1 <- y[-1L, , drop = FALSE]
  y0 <- y[-n_rows, , drop = FALSE]
  ok <- stats::complete.cases(y1) & stats::complete.cases(y0)
  n <- sum(ok)
  if (n < k + 2L) {
    # nolint start
    return(failed)
    # nolint end
  }
  y1 <- y1[ok, , drop = FALSE]
  y0 <- y0[ok, , drop = FALSE]
  if (isTRUE(center)) {
    intercept <- model$mu
  } else {
    intercept <- model$alpha
  }
  intercept_free <- all(intercept$free)
  if (intercept_free) {
    x <- cbind(1, y0)
    off <- 1L
  } else {
    m <- c(intercept$values)
    if (isTRUE(center)) {
      # y_t - mu = beta (y_{t - 1} - mu) + zeta_t
      y1 <- sweep(x = y1, MARGIN = 2L, STATS = m)
      x <- sweep(x = y0, MARGIN = 2L, STATS = m)
    } else {
      # y_t - alpha = beta y_{t - 1} + zeta_t
      y1 <- sweep(x = y1, MARGIN = 2L, STATS = m)
      x <- y0
    }
    off <- 0L
  }
  p <- ncol(x)
  if (qr(x)$rank < p) {
    # nolint start
    return(failed)
    # nolint end
  }
  # coefficients: y1 = x %*% coefs + e, coefs is p by k
  # (column i is the equation of variable i)
  beta_free <- model$beta$free
  beta_values <- model$beta$values
  free <- matrix(data = TRUE, nrow = p, ncol = k)
  fixed <- matrix(data = 0, nrow = p, ncol = k)
  free[off + seq_len(k), ] <- t(beta_free)
  fixed[off + seq_len(k), ] <- t(beta_values)
  fixed[free] <- 0
  free_vec <- c(free)
  xtx <- crossprod(x)
  Resid <- function(coefs) {
    y1 - x %*% coefs
  }
  Psi <- function(e) {
    out <- crossprod(e) / n
    out <- 0.5 * (out + t(out))
    if (isTRUE(psi_diag)) {
      out <- diag(x = diag(out), nrow = k)
    }
    out
  }
  coefs <- fixed
  if (all(free_vec)) {
    # least squares, equation by equation (the same regressors)
    coefs <- solve(xtx, crossprod(x, y1))
    psi <- Psi(Resid(coefs))
  } else {
    # iterated feasible GLS (SUR) with fixed elements
    psi <- diag(k)
    for (iter in seq_len(500L)) {
      psi_inv <- solve(psi)
      normal <- kronecker(psi_inv, xtx)[free_vec, free_vec, drop = FALSE]
      rhs <- c(crossprod(x, Resid(fixed)) %*% psi_inv)[free_vec]
      coefs <- fixed
      coefs[free] <- solve(normal, rhs)
      psi_new <- Psi(Resid(coefs))
      done <- max(abs(psi_new - psi)) < 1e-12 * (1 + max(abs(psi)))
      psi <- psi_new
      if (done) {
        break
      }
    }
  }
  if (any(!is.finite(psi)) || any(diag(psi) <= 0)) {
    # nolint start
    return(failed)
    # nolint end
  }
  psi_inv <- solve(psi)
  e <- Resid(coefs)
  normal <- kronecker(psi_inv, xtx)[free_vec, free_vec, drop = FALSE]
  bread <- solve(normal)
  # parameter vector theta = (intercept, vec beta, vech psi)
  # as a linear function of (vec coefs, vech psi), up to mu
  beta <- t(coefs[off + seq_len(k), , drop = FALSE])
  lower <- which(lower.tri(psi, diag = TRUE), arr.ind = TRUE)
  if (isTRUE(psi_diag)) {
    lower <- lower[lower[, 1L] == lower[, 2L], , drop = FALSE]
  }
  n_coef <- p * k
  n_psi <- nrow(lower)
  # map from vec coefs to (alpha, vec beta)
  idx_alpha <- if (intercept_free) {
    (seq_len(k) - 1L) * p + 1L
  } else {
    integer(0)
  }
  idx_beta <- c(
    outer(
      X = seq_len(k),
      Y = seq_len(k),
      FUN = function(i, j) {
        (i - 1L) * p + off + j
      }
    )
  )
  n_int <- length(idx_alpha)
  n_theta <- n_int + k * k + n_psi
  jac <- matrix(data = 0, nrow = n_theta, ncol = n_coef + n_psi)
  jac[seq_len(n_int), idx_alpha] <- diag(n_int)
  jac[n_int + seq_len(k * k), idx_beta] <- diag(k * k)
  jac[n_int + k * k + seq_len(n_psi), n_coef + seq_len(n_psi)] <- diag(n_psi)
  intercept_est <- if (intercept_free) {
    coefs[1L, ]
  } else {
    numeric(0)
  }
  if (intercept_free && isTRUE(center)) {
    # mu = (I - beta)^{-1} alpha, by the delta method
    a_inv <- solve(diag(k) - beta)
    mu <- c(a_inv %*% intercept_est)
    jac_mu <- cbind(
      a_inv,
      kronecker(t(mu), a_inv)
    )
    jac[seq_len(k), ] <- jac_mu %*% jac[seq_len(k + k * k), , drop = FALSE]
    intercept_est <- mu
  }
  psi_est <- psi[lower]
  est <- c(intercept_est, c(beta), psi_est)
  int_name <- if (isTRUE(center)) "mu" else "alpha"
  names(est) <- c(
    if (intercept_free) {
      paste0(int_name, "[", seq_len(k), ",1]")
    },
    paste0(
      "beta[",
      rep(x = seq_len(k), times = k),
      ",",
      rep(x = seq_len(k), each = k),
      "]"
    ),
    paste0("psi[", lower[, 1L], ",", lower[, 2L], "]")
  )
  # covariance of (vec coefs, vech psi): model based
  cov_coef <- matrix(data = 0, nrow = n_coef, ncol = n_coef)
  cov_coef[free_vec, free_vec] <- bread
  cov_psi <- matrix(data = 0, nrow = n_psi, ncol = n_psi)
  for (a in seq_len(n_psi)) {
    for (b in seq_len(n_psi)) {
      i <- lower[a, 1L]
      j <- lower[a, 2L]
      r <- lower[b, 1L]
      s <- lower[b, 2L]
      cov_psi[a, b] <- (psi[i, r] * psi[j, s] + psi[i, s] * psi[j, r]) / n
    }
  }
  cov_full <- matrix(data = 0, nrow = n_coef + n_psi, ncol = n_coef + n_psi)
  cov_full[seq_len(n_coef), seq_len(n_coef)] <- cov_coef
  cov_full[n_coef + seq_len(n_psi), n_coef + seq_len(n_psi)] <- cov_psi
  # robust: influence functions of (vec coefs, vech psi)
  infl <- matrix(data = 0, nrow = n, ncol = n_coef + n_psi)
  score <- t(
    vapply(
      X = seq_len(n),
      FUN = function(t) {
        c(outer(x[t, ], c(psi_inv %*% e[t, ])))
      },
      FUN.VALUE = numeric(n_coef)
    )
  )
  infl[, which(free_vec)] <- score[, free_vec, drop = FALSE] %*% bread
  infl[, n_coef + seq_len(n_psi)] <- t(
    vapply(
      X = seq_len(n),
      FUN = function(t) {
        (e[t, lower[, 1L]] * e[t, lower[, 2L]] - psi_est) / n
      },
      FUN.VALUE = numeric(n_psi)
    )
  )
  cov_robust <- crossprod(infl)
  vcov_model <- jac %*% cov_full %*% t(jac)
  vcov_robust <- jac %*% cov_robust %*% t(jac)
  dimnames(vcov_model) <- dimnames(vcov_robust) <- list(
    names(est),
    names(est)
  )
  if (!all(parnames %in% names(est))) {
    # nolint start
    return(failed)
    # nolint end
  }
  m2ll <- n * (k * log(2 * pi) + c(determinant(psi)$modulus)) +
    sum((e %*% psi_inv) * e)
  list(
    coef = est[parnames],
    vcov = vcov_model[parnames, parnames, drop = FALSE],
    vcov_robust = vcov_robust[parnames, parnames, drop = FALSE],
    m2ll = m2ll,
    n = n,
    stable = max(Mod(eigen(beta, only.values = TRUE)$values)) < 1,
    converged = all(is.finite(est))
  )
}
