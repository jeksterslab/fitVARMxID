# -2 log-likelihood of one series by a Kalman filter in base R, with no
# OpenMx; a missing value leaves its row of the measurement equation out.
# y: one row per time point; gaps: the interval before each later row
Kalman <- function(par,
                   y,
                   gaps,
                   ct) {
  k <- ncol(x = y)
  iden <- diag(x = k)
  lhs <- if (ct) {
    -(par$beta %x% iden + iden %x% par$beta)
  } else {
    diag(x = k * k) - par$beta %x% par$beta
  }
  # `tol = 0`: variables in very different units are not a singular matrix
  v <- matrix(
    data = solve(a = lhs, b = c(par$psi), tol = 0),
    nrow = k
  )
  v <- 0.5 * (v + t(x = v))
  each <- unique(x = gaps)
  step <- match(x = gaps, table = each)
  if (ct) {
    eig <- eigen(x = par$beta)
    inv <- solve(a = eig$vectors, tol = 0)
  }
  phi <- lapply(
    X = each,
    FUN = function(gap) {
      if (ct) {
        Re(z = eig$vectors %*% (exp(x = eig$values * gap) * inv))
      } else {
        par$beta
      }
    }
  )
  q <- lapply(
    X = phi,
    FUN = function(x) {
      v - x %*% v %*% t(x = x)
    }
  )
  dev <- t(x = y) - par$mu
  state <- rep(x = 0, times = k)
  p <- v
  out <- 0
  for (i in seq_len(length.out = nrow(x = y))) {
    if (i > 1) {
      j <- step[i - 1]
      state <- phi[[j]] %*% state
      p <- phi[[j]] %*% p %*% t(x = phi[[j]]) + q[[j]]
    }
    seen <- which(x = !is.na(x = dev[, i]))
    if (length(x = seen) > 0) {
      root <- chol(x = p[seen, seen] + par$theta[seen, seen])
      gain <- p[, seen, drop = FALSE] %*% chol2inv(x = root)
      e <- dev[seen, i] - state[seen]
      z <- backsolve(r = root, x = e, transpose = TRUE)
      out <- out + length(x = seen) * log(x = 2 * pi) +
        2 * sum(log(x = diag(x = root))) + sum(z^2)
      state <- state + gain %*% e
      p <- p - gain %*% p[seen, , drop = FALSE]
      p <- 0.5 * (p + t(x = p))
    }
  }
  out
}
