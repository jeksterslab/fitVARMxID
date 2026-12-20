# the Kalman filter checks by condition and fit. value: |difference| of
# -2LL at the estimates, relative; lower: how far optim() got below the fit;
# control: the smallest change of -2LL with a wrong coefficient, relative
SumAgreement <- function(dir) {
  files <- list.files(path = dir, pattern = "\\.Rds$", full.names = TRUE)
  data <- do.call(what = "rbind", args = lapply(X = files, FUN = readRDS))
  data$value <- abs(x = data$kalman / data$m2ll - 1)
  data$lower <- data$kalman - data$lowest
  data$control <- abs(x = data$wrong / data$m2ll - 1)
  groups <- split(
    x = data,
    f = list(data$model, data$method),
    drop = TRUE
  )
  out <- do.call(
    what = "rbind",
    args = lapply(
      X = groups,
      FUN = function(x) {
        data.frame(
          model = x$model[1],
          method = x$method[1],
          fits = nrow(x = x),
          max_value = max(x$value),
          max_lower = max(x$lower),
          min_control = min(x$control),
          fail_value = sum(x$value > 1e-6),
          fail_lower = sum(x$lower > 1e-4),
          seconds = stats::median(x = x$seconds)
        )
      }
    )
  )
  rownames(x = out) <- NULL
  out
}
