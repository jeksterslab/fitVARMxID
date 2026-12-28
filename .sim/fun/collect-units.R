# every cell of Layer 3, one row per fit, with the outcomes of the spec.
# tolerance: `m2ll` and `log_se` of sim-args-units.R
CollectUnits <- function(dir,
                         tolerance) {
  files <- list.files(path = dir, pattern = "\\.Rds$", full.names = TRUE)
  do.call(
    what = "rbind",
    args = lapply(
      X = files,
      FUN = function(file) {
        cell <- readRDS(file = file)
        ref <- cell$reference
        do.call(
          what = "rbind",
          args = lapply(
            X = seq_along(along.with = cell$fits),
            FUN = function(i) {
              fit <- cell$fits[[i]]
              converged <- is.na(x = fit$failure)
              name <- names(x = ref$est)
              distance <- NA_real_
              log_se <- NA_real_
              if (converged && !ref$boundary) {
                distance <- max(abs(x = fit$est[name] - ref$est) / ref$se)
                # a standard error that is missing is wrong
                log_se <- max(abs(x = log(x = fit$se[name] / ref$se)))
                if (is.na(x = log_se)) {
                  log_se <- Inf
                }
              }
              # -2LL of the filter at the estimates, not that of OpenMx
              off <- ref$fits[i] - ref$m2ll
              m2ll_ok <- converged && isTRUE(x = off <= tolerance$m2ll)
              se_ok <- ref$boundary || isTRUE(x = log_se <= tolerance$log_se)
              data.frame(
                model = cell$model,
                repid = cell$repid,
                unit = cell$grid$unit[i],
                arm = cell$grid$arm[i],
                boundary = ref$boundary,
                crashed = cell$crashed,
                outcome = if (!converged) {
                  fit$failure
                } else if (!m2ll_ok) {
                  "wrong -2LL"
                } else if (!se_ok) {
                  "wrong SE"
                } else {
                  "usable"
                },
                off = off,
                # the reported -2LL against the filter, relative
                reported = abs(x = fit$m2ll - ref$fits[i]) /
                  max(1, abs(x = ref$fits[i])),
                distance = distance,
                log_se = log_se,
                seconds = fit$seconds,
                step = fit$step,
                at_bounds = fit$at_bounds,
                condition_raw = fit$condition_raw,
                condition_unit = fit$condition_unit,
                message = fit$message
              )
            }
          )
        )
      }
    )
  )
}
