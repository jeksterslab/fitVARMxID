# the population values, the simulator, and the fits of one condition
Condition <- function(name) {
  big <- name %in% c("dt", "ct", "ct-long")
  ct <- startsWith(x = name, prefix = "ct")
  error <- if (name == "dt-error-full") {
    "full"
  } else if (grepl(pattern = "error", x = name, fixed = TRUE)) {
    "diag"
  } else {
    "none"
  }
  time <- switch(
    EXPR = name,
    "ct-irregular" = 500L,
    "dt-short" = 50L,
    "dt-ols" = 50L,
    "dt-missing" = 500L,
    "ct-short" = 100L,
    "dt-persistent" = 100L,
    "dt-panel" = 100L,
    "dt-error-long" = 4000L,
    # Layer 3 (the units); dt-error-units has the 1000 of dt-error
    "dt-units" = 200L,
    "ct-units" = 200L,
    1000L
  )
  k <- if (big) {
    3L
  } else {
    2L
  }
  beta <- if (name == "dt-persistent") {
    matrix(data = c(0.9, 0.05, 0, 0.9), nrow = 2L)
  } else {
    PopulationBeta(big = big, ct = ct)
  }
  psi <- if (big) {
    0.1 * diag(x = k)
  } else {
    matrix(data = c(1, 0.3, 0.3, 1), nrow = k)
  }
  theta <- switch(
    EXPR = error,
    none = 0 * diag(x = k),
    diag = 0.3 * diag(x = k),
    full = matrix(data = c(0.3, 0.1, 0.1, 0.3), nrow = k)
  )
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
  } else if (name == "dt-ols") {
    list(center = center, ols = list(center = TRUE, method = "ols"))
  } else if (name == "dt-persistent") {
    list(center = center, stable = list(center = TRUE, stable = TRUE))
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
    irregular = name %in% c("ct-irregular", "ct-short", "ct-units"),
    # the proportion of missing values
    missing = if (name == "dt-missing") {
      0.2
    } else {
      0
    },
    # dt-panel: the parameters of each person
    people = if (name == "dt-panel") {
      People(n = 20L)
    } else {
      NULL
    },
    mu = mu,
    alpha = alpha,
    beta = beta,
    psi = psi,
    theta = theta,
    fits = fits
  )
}
