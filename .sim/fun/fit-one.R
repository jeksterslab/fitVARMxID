# one FitVARMxID() call on one series; an error is a result, with its message
FitOne <- function(data,
                   condition,
                   args,
                   seed) {
  start <- proc.time()[["elapsed"]]
  out <- tryCatch(
    expr = {
      fit <- do.call(
        what = fitVARMxID::FitVARMxID,
        args = c(
          list(
            data = data,
            observed = paste0("y", seq_len(length.out = condition$k)),
            id = "id",
            time = if (condition$ct) {
              "time"
            } else {
              NULL
            },
            ct = condition$ct,
            error = if (condition$error) {
              "diag"
            } else {
              "none"
            },
            control = fitVARMxID::FitVARMxIDControl(
              seed = seed,
              silent = TRUE,
              ncores = 1
            )
          ),
          args
        )
      )
      converged <- isTRUE(
        x = unname(obj = fitVARMxID::converged(object = fit)[1])
      )
      est <- stats::coef(object = fit)[[1]]
      se <- suppressWarnings(
        expr = sqrt(x = diag(x = stats::vcov(object = fit)[[1]]))
      )
      list(
        est = est,
        se = se,
        diagnostics = fit$diagnostics,
        failure = if (converged) {
          NA_character_
        } else {
          "nonconvergence"
        },
        message = NA_character_
      )
    },
    error = function(e) {
      list(
        est = NULL,
        se = NULL,
        diagnostics = NULL,
        failure = "error",
        message = conditionMessage(c = e)
      )
    }
  )
  out$seconds <- proc.time()[["elapsed"]] - start
  out
}
