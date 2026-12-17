# the population values, the simulator, and the fits of one condition
Condition <- function(name) {
  big <- name %in% c("dt", "ct", "ct-long")
  ct <- startsWith(x = name, prefix = "ct")
  error <- grepl(pattern = "error", x = name, fixed = TRUE)
  time <- switch(
    EXPR = name,
    "ct-irregular" = 500L,
    "dt-short" = 50L,
    "dt-error-long" = 4000L,
    1000L
  )
  k <- if (big) {
    3L
  } else {
    2L
  }
  beta <- PopulationBeta(big = big, ct = ct)
  psi <- if (big) {
    0.1 * diag(x = k)
  } else {
    matrix(data = c(1, 0.3, 0.3, 1), nrow = k)
  }
  theta <- if (error) {
    0.3 * diag(x = k)
  } else {
    0 * diag(x = k)
  }
  # the intercepts of the vignettes: set.seed(42); runif(3)
  alpha <- if (big) {
    c(0.914806, 0.9370754, 0.2861395)
  } else if (ct) {
    c(-beta %*% c(1, 2))
  } else {
    c((diag(x = k) - beta) %*% c(1, 2))
  }
  mu <- if (ct) {
    c(-solve(a = beta, b = alpha))
  } else {
    c(solve(a = diag(x = k) - beta, b = alpha))
  }
  center <- list(center = TRUE)
  fits <- if (name %in% c("dt", "ct")) {
    list(center = center, intercept = list(center = FALSE))
  } else if (name == "dt-short") {
    list(
      center = center,
      small = list(center = TRUE, se = "small", bias_correct = TRUE)
    )
  } else {
    list(center = center)
  }
  list(
    name = name,
    k = k,
    time = time,
    ct = ct,
    error = error,
    # ct-long: 4 times the time span of ct, with the same number of points
    delta_t = switch(
      EXPR = name,
      "ct" = 0.1,
      "ct-long" = 0.4,
      0.5
    ),
    irregular = name == "ct-irregular",
    mu = mu,
    alpha = alpha,
    beta = beta,
    psi = psi,
    theta = theta,
    fits = fits
  )
}
