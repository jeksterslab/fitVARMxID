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
  k <- length(x = observed)
  failed <- list(
    coef = stats::setNames(
      object = rep(x = NA_real_, times = length(x = parnames)),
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
    x = model$data$observed[, observed, drop = FALSE]
  )
  y <- sweep(
    x = y,
    MARGIN = 2L,
    STATS = c(model$nu$values)
  )
  n_rows <- nrow(x = y)
  out <- failed
  usable <- n_rows >= 3L
  if (usable) {
    y1 <- y[-1L, , drop = FALSE]
    y0 <- y[-n_rows, , drop = FALSE]
    ok <- stats::complete.cases(y1) & stats::complete.cases(y0)
    n <- sum(ok)
    usable <- n >= k + 2L
  }
  if (usable) {
    y1 <- y1[ok, , drop = FALSE]
    y0 <- y0[ok, , drop = FALSE]
    if (isTRUE(x = center)) {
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
      if (isTRUE(x = center)) {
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
    p <- ncol(x = x)
    usable <- qr(x = x)$rank >= p
  }
  if (usable) {
    # coefficients: y1 = x %*% coefs + e, coefs is p by k
    # (column i is the equation of variable i)
    beta_free <- model$beta$free
    beta_values <- model$beta$values
    free <- matrix(data = TRUE, nrow = p, ncol = k)
    fixed <- matrix(data = 0, nrow = p, ncol = k)
    free[off + seq_len(length.out = k), ] <- t(beta_free)
    fixed[off + seq_len(length.out = k), ] <- t(beta_values)
    fixed[free] <- 0
    free_vec <- c(free)
    xtx <- crossprod(x = x)
    Resid <- function(coefs) {
      y1 - x %*% coefs
    }
    Psi <- function(e) {
      out <- crossprod(x = e) / n
      out <- 0.5 * (out + t(out))
      if (isTRUE(x = psi_diag)) {
        out <- diag(x = diag(x = out), nrow = k)
      }
      out
    }
    Regular <- function(x) {
      # fewer residual degrees of freedom than variables,
      # or a perfect fit, give a singular psi
      all(is.finite(x = x)) && all(diag(x = x) > 0) &&
        rcond(x = stats::cov2cor(V = x)) > 1e-12
    }
    finished <- TRUE
    coefs <- fixed
    if (all(free_vec)) {
      # least squares, equation by equation (the same regressors)
      coefs <- solve(a = xtx, b = crossprod(x = x, y = y1))
      psi <- Psi(Resid(coefs))
    } else {
      # iterated feasible GLS (SUR) with fixed elements
      psi <- diag(x = k)
      finished <- !any(free_vec)
      for (iter in seq_len(length.out = 500L)) {
        if (!Regular(x = psi)) {
          break
        }
        psi_inv <- solve(a = psi)
        normal <- kronecker(X = psi_inv, Y = xtx)
        normal <- normal[free_vec, free_vec, drop = FALSE]
        rhs <- c(crossprod(x = x, y = Resid(fixed)) %*% psi_inv)[free_vec]
        coefs <- fixed
        if (any(free_vec)) {
          coefs[free] <- solve(a = normal, b = rhs)
        }
        psi_new <- Psi(Resid(coefs))
        done <- max(abs(x = psi_new - psi)) < 1e-12 * (1 + max(abs(x = psi)))
        psi <- psi_new
        if (done) {
          finished <- TRUE
          break
        }
      }
    }
    usable <- Regular(x = psi)
  }
  if (usable) {
    psi_inv <- solve(a = psi)
    e <- Resid(coefs)
    normal <- kronecker(X = psi_inv, Y = xtx)[free_vec, free_vec, drop = FALSE]
    # no free regression coefficient: an empty block
    bread <- if (any(free_vec)) {
      solve(a = normal)
    } else {
      normal
    }
    # parameter vector theta = (intercept, vec beta, vech psi)
    # as a linear function of (vec coefs, vech psi), up to mu
    beta <- t(coefs[off + seq_len(length.out = k), , drop = FALSE])
    lower <- which(x = lower.tri(x = psi, diag = TRUE), arr.ind = TRUE)
    if (isTRUE(x = psi_diag)) {
      lower <- lower[lower[, 1L] == lower[, 2L], , drop = FALSE]
    }
    n_coef <- p * k
    n_psi <- nrow(x = lower)
    # map from vec coefs to (alpha, vec beta)
    idx_alpha <- if (intercept_free) {
      (seq_len(length.out = k) - 1L) * p + 1L
    } else {
      integer(length = 0)
    }
    idx_beta <- c(
      outer(
        X = seq_len(length.out = k),
        Y = seq_len(length.out = k),
        FUN = function(i, j) {
          (i - 1L) * p + off + j
        }
      )
    )
    n_int <- length(x = idx_alpha)
    n_theta <- n_int + k * k + n_psi
    jac <- matrix(data = 0, nrow = n_theta, ncol = n_coef + n_psi)
    jac[seq_len(length.out = n_int), idx_alpha] <- diag(x = n_int)
    jac[n_int + seq_len(length.out = k * k), idx_beta] <- diag(x = k * k)
    rows_psi <- n_int + k * k + seq_len(length.out = n_psi)
    cols_psi <- n_coef + seq_len(length.out = n_psi)
    jac[rows_psi, cols_psi] <- diag(x = n_psi)
    intercept_est <- if (intercept_free) {
      coefs[1L, ]
    } else {
      numeric(length = 0)
    }
    if (intercept_free && isTRUE(x = center)) {
      # mu = (I - beta)^{-1} alpha, by the delta method
      a_inv <- solve(a = diag(x = k) - beta)
      mu <- c(a_inv %*% intercept_est)
      jac_mu <- cbind(
        a_inv,
        kronecker(X = t(mu), Y = a_inv)
      )
      rows_ab <- seq_len(length.out = k + k * k)
      jac[seq_len(length.out = k), ] <- jac_mu %*% jac[rows_ab, , drop = FALSE]
      intercept_est <- mu
    }
    psi_est <- psi[lower]
    est <- c(intercept_est, c(beta), psi_est)
    int_name <- if (isTRUE(x = center)) {
      "mu"
    } else {
      "alpha"
    }
    names(x = est) <- c(
      if (intercept_free) {
        paste0(int_name, "[", seq_len(length.out = k), ",1]")
      },
      paste0(
        "beta[",
        rep(x = seq_len(length.out = k), times = k),
        ",",
        rep(x = seq_len(length.out = k), each = k),
        "]"
      ),
      paste0("psi[", lower[, 1L], ",", lower[, 2L], "]")
    )
    # covariance of (vec coefs, vech psi): model based
    cov_coef <- matrix(data = 0, nrow = n_coef, ncol = n_coef)
    cov_coef[free_vec, free_vec] <- bread
    cov_psi <- matrix(data = 0, nrow = n_psi, ncol = n_psi)
    for (a in seq_len(length.out = n_psi)) {
      for (b in seq_len(length.out = n_psi)) {
        i <- lower[a, 1L]
        j <- lower[a, 2L]
        r <- lower[b, 1L]
        s <- lower[b, 2L]
        cov_psi[a, b] <- (psi[i, r] * psi[j, s] + psi[i, s] * psi[j, r]) / n
      }
    }
    cov_full <- matrix(data = 0, nrow = n_coef + n_psi, ncol = n_coef + n_psi)
    idx_coef <- seq_len(length.out = n_coef)
    idx_psi <- n_coef + seq_len(length.out = n_psi)
    cov_full[idx_coef, idx_coef] <- cov_coef
    cov_full[idx_psi, idx_psi] <- cov_psi
    # robust: influence functions of (vec coefs, vech psi)
    infl <- matrix(data = 0, nrow = n, ncol = n_coef + n_psi)
    w <- e %*% psi_inv
    score <- x[, rep(x = seq_len(length.out = p), times = k), drop = FALSE] *
      w[, rep(x = seq_len(length.out = k), each = p), drop = FALSE]
    infl[, which(x = free_vec)] <- score[, free_vec, drop = FALSE] %*% bread
    infl[, n_coef + seq_len(length.out = n_psi)] <- (
      e[, lower[, 1L], drop = FALSE] * e[, lower[, 2L], drop = FALSE] -
        rep(x = psi_est, each = n)
    ) / n
    cov_robust <- crossprod(x = infl)
    vcov_model <- jac %*% cov_full %*% t(jac)
    vcov_robust <- jac %*% cov_robust %*% t(jac)
    dimnames(x = vcov_model) <- dimnames(x = vcov_robust) <- list(
      names(x = est),
      names(x = est)
    )
    usable <- all(parnames %in% names(x = est))
  }
  if (usable) {
    m2ll <- n * (k * log(x = 2 * pi) + c(determinant(x = psi)$modulus)) +
      sum((e %*% psi_inv) * e)
    out <- list(
      coef = est[parnames],
      vcov = vcov_model[parnames, parnames, drop = FALSE],
      vcov_robust = vcov_robust[parnames, parnames, drop = FALSE],
      m2ll = m2ll,
      n = n,
      stable = max(Mod(z = eigen(x = beta, only.values = TRUE)$values)) < 1,
      converged = finished && all(is.finite(x = est))
    )
  }
  out
}
