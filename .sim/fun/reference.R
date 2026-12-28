# the reference of one series, in the original units and with no OpenMx: the
# lowest -2LL that the Kalman filter finds from the best of the estimates,
# and the standard errors from the Hessian of the filter there.
# est: a list of named vectors (coef() in the original units), or NULLs
Reference <- function(data,
                      condition,
                      est) {
  k <- condition$k
  ct <- condition$ct
  y <- as.matrix(x = data[, paste0("y", seq_len(length.out = k))])
  gaps <- if (ct) {
    diff(x = data$time)
  } else {
    rep(x = 1, times = nrow(x = data) - 1)
  }
  Value <- function(par) {
    tryCatch(
      expr = Kalman(par = par, y = y, gaps = gaps, ct = ct),
      error = function(e) {
        NA_real_
      }
    )
  }
  par <- lapply(
    X = est,
    FUN = function(x) {
      if (!is.null(x = x)) {
        Matrices(x = x, k = k, ct = ct)
      }
    }
  )
  m2ll <- vapply(
    X = par,
    FUN = function(x) {
      if (is.null(x = x)) {
        NA_real_
      } else {
        Value(par = x)
      }
    },
    FUN.VALUE = numeric(length = 1)
  )
  best <- if (all(is.na(x = m2ll))) {
    # no estimates at all: from the population
    list(m2ll = Inf, par = condition[c("mu", "beta", "psi", "theta")])
  } else {
    list(m2ll = min(m2ll, na.rm = TRUE), par = par[[which.min(x = m2ll)]])
  }
  new <- tryCatch(
    expr = KalmanFit(par = best$par, y = y, gaps = gaps, condition = condition),
    error = function(e) {
      NULL
    }
  )
  if (!is.null(x = new) && new$m2ll < best$m2ll) {
    best <- new
  }
  # the parameters in the order of `at`, and back
  name <- ParameterNames(condition = condition)
  at <- vapply(
    X = name,
    FUN = function(x) {
      Element(par = best$par, name = x)
    },
    FUN.VALUE = numeric(length = 1)
  )
  Along <- function(x) {
    Value(par = Matrices(
      x = stats::setNames(object = x, nm = name),
      k = k,
      ct = ct
    ))
  }
  se <- FilterSE(at = at, fn = Along, value = best$m2ll)
  variance <- diag(x = stats::var(x = y, na.rm = TRUE))
  small <- c(
    diag(x = best$par$psi) <= 1e-4 * variance,
    if (condition$error != "none") {
      diag(x = best$par$theta) <= 1e-4 * variance
    }
  )
  list(
    m2ll = best$m2ll,
    est = at,
    se = se,
    # no regular standard errors: a variance near zero, or a Hessian that is
    # not positive definite
    boundary = any(small) || anyNA(x = se),
    fits = m2ll
  )
}
