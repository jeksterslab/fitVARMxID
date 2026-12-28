# one maximum likelihood fit against the Kalman filter: -2LL at the
# estimates, the lowest -2LL that optim() finds from there, and, as a
# negative control, -2LL with one coefficient off by 0.05
Agree <- function(est,
                  m2ll,
                  data,
                  condition) {
  k <- condition$k
  ct <- condition$ct
  y <- as.matrix(x = data[, paste0("y", seq_len(length.out = k))])
  gaps <- if (ct) {
    diff(x = data$time)
  } else {
    rep(x = 1, times = nrow(x = data) - 1)
  }
  par <- Matrices(x = est, k = k, ct = ct)
  best <- KalmanFit(par = par, y = y, gaps = gaps, condition = condition)
  wrong <- par
  wrong$beta[1, 1] <- wrong$beta[1, 1] - 0.05
  data.frame(
    m2ll = m2ll,
    kalman = Kalman(par = par, y = y, gaps = gaps, ct = ct),
    lowest = best$m2ll,
    wrong = Kalman(par = wrong, y = y, gaps = gaps, ct = ct)
  )
}
