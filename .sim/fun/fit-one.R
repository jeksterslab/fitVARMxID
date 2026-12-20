# one FitVARMxID() call; an error is a result, with its message
# id: the id to return (one series), or every id of `data` (a list)
FitOne <- function(data,
                   condition,
                   args,
                   seed,
                   id = 1) {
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
            error = condition$error,
            control = fitVARMxID::FitVARMxIDControl(
              seed = seed,
              silent = TRUE,
              ncores = 1
            )
          ),
          args
        )
      )
      # once for every id: both go over all the ids of the fit
      est <- stats::coef(object = fit)
      vcov <- stats::vcov(object = fit)
      lapply(
        X = as.character(x = id),
        FUN = function(i) {
          TakeFit(fit = fit, est = est[[i]], vcov = vcov[[i]], id = i)
        }
      )
    },
    error = function(e) {
      rep(
        x = list(
          list(
            est = NULL,
            se = NULL,
            diagnostics = NULL,
            failure = "error",
            message = conditionMessage(c = e)
          )
        ),
        times = length(x = id)
      )
    }
  )
  seconds <- (proc.time()[["elapsed"]] - start) / length(x = id)
  out <- lapply(
    X = seq_along(along.with = id),
    FUN = function(i) {
      c(out[[i]], list(id = id[i], seconds = seconds))
    }
  )
  if (length(x = id) == 1) {
    out <- out[[1]]
  }
  out
}
