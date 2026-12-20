# bias, RMSE, coverage, and SE ratio of each parameter, with the flags of the
# spec, over the fits that converged; dt-panel: over people too, each
# against their own population values
SumParameters <- function(data) {
  ok <- data[is.na(x = data$failure) & !is.na(x = data$est), ]
  groups <- split(
    x = ok,
    f = list(ok$model, ok$method, ok$parameter),
    drop = TRUE
  )
  z <- stats::qnorm(p = 0.975)
  out <- lapply(
    X = groups,
    FUN = function(x) {
      r <- nrow(x = x)
      population <- if (length(x = unique(x = x$population)) == 1) {
        x$population[1]
      } else {
        NA_real_
      }
      error <- x$est - x$population
      bias <- mean(x = error)
      sd_est <- stats::sd(x = error)
      covered <- abs(x = error) <= z * x$se
      data.frame(
        model = x$model[1],
        method = x$method[1],
        parameter = x$parameter[1],
        population = population,
        reps = r,
        bias = bias,
        relative_bias = if (population %in% 0) {
          abs(x = bias)
        } else {
          bias / population
        },
        rmse = sqrt(x = mean(x = error^2)),
        coverage = mean(x = covered, na.rm = TRUE),
        no_se = mean(x = is.na(x = x$se)),
        se_ratio = mean(x = x$se, na.rm = TRUE) / sd_est,
        bias_z = bias / (sd_est / sqrt(x = r))
      )
    }
  )
  out <- do.call(what = "rbind", args = out)
  out$flag_coverage <- out$coverage < 0.925 | out$coverage > 0.975
  out$flag_bias <- abs(x = out$bias_z) > 3
  out$flag_se <- out$se_ratio < 0.9 | out$se_ratio > 1.1
  rownames(x = out) <- NULL
  out
}
