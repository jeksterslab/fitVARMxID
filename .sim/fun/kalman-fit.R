# the lowest -2LL that optim() finds from `par` with the Kalman filter, and
# the matrices there; no OpenMx
KalmanFit <- function(par,
                      y,
                      gaps,
                      condition) {
  k <- condition$k
  ct <- condition$ct
  low <- lower.tri(x = par$psi)
  # free covariances: the Cholesky factor, its diagonal in logarithms
  Pack <- function(x, diagonal) {
    root <- t(x = chol(x = x))
    c(
      log(x = diag(x = root)),
      if (!diagonal) {
        root[low]
      }
    )
  }
  Open <- function(x, diagonal) {
    root <- diag(x = exp(x = x[seq_len(length.out = k)]), nrow = k)
    if (!diagonal) {
      root[low] <- x[-seq_len(length.out = k)]
    }
    root %*% t(x = root)
  }
  error <- condition$error != "none"
  blocks <- list(
    mu = par$mu,
    beta = c(par$beta),
    psi = Pack(x = par$psi, diagonal = FALSE),
    theta = if (error) {
      Pack(x = par$theta, diagonal = condition$error == "diag")
    }
  )
  where <- rep(x = names(x = blocks), times = lengths(x = blocks))
  Now <- function(x) {
    list(
      mu = x[where == "mu"],
      beta = matrix(data = x[where == "beta"], nrow = k),
      psi = Open(x = x[where == "psi"], diagonal = FALSE),
      theta = if (error) {
        Open(x = x[where == "theta"], diagonal = condition$error == "diag")
      } else {
        par$theta
      }
    )
  }
  Value <- function(x) {
    now <- Now(x = x)
    eig <- eigen(x = now$beta, only.values = TRUE)$values
    stable <- if (ct) {
      max(Re(z = eig)) < 0
    } else {
      max(Mod(z = eig)) < 1
    }
    # not stationary: outside the model
    if (stable) {
      tryCatch(
        expr = Kalman(par = now, y = y, gaps = gaps, ct = ct),
        error = function(e) {
          1e10
        }
      )
    } else {
      1e10
    }
  }
  start <- unlist(x = blocks, use.names = FALSE)
  best <- stats::optim(
    par = start,
    fn = Value,
    method = "BFGS",
    control = list(
      maxit = 100,
      reltol = 1e-12,
      ndeps = rep(x = 1e-4, times = length(x = start))
    )
  )
  list(m2ll = best$value, par = Now(x = best$par))
}
