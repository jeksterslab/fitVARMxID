# one series from simStateSpace, started in the stationary distribution
Simulate <- function(condition) {
  k <- condition$k
  # theta is diagonal, so its square root is its Cholesky factor
  theta_l <- sqrt(x = condition$theta)
  psi_l <- t(x = chol(x = condition$psi))
  out <- if (condition$ct) {
    delta_t <- if (condition$irregular) {
      stats::runif(n = condition$time - 1L, min = 0.2, max = 1.3)
    } else {
      condition$delta_t
    }
    sigma0 <- simStateSpace::LinSDECovEta(
      phi = condition$beta,
      sigma = condition$psi
    )
    simStateSpace::SimSSMLinSDEFixed(
      n = 1,
      time = condition$time,
      delta_t = delta_t,
      mu0 = condition$mu,
      sigma0_l = t(x = chol(x = sigma0)),
      iota = condition$alpha,
      phi = condition$beta,
      sigma_l = psi_l,
      nu = rep(x = 0, times = k),
      lambda = diag(x = k),
      theta_l = theta_l,
      type = 0
    )
  } else {
    sigma0 <- simStateSpace::SSMCovEta(
      beta = condition$beta,
      psi = condition$psi
    )
    simStateSpace::SimSSMFixed(
      n = 1,
      time = condition$time,
      delta_t = 1,
      mu0 = condition$mu,
      sigma0_l = t(x = chol(x = sigma0)),
      alpha = condition$alpha,
      beta = condition$beta,
      psi_l = psi_l,
      nu = rep(x = 0, times = k),
      lambda = diag(x = k),
      theta_l = theta_l,
      type = 0
    )
  }
  as.data.frame(x = out)
}
