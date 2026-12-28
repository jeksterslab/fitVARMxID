# one fit of one arm in one unit; its estimates, standard errors, and -2LL
# in the original units. `failure`: NA (converged), "nonconvergence",
# "limit", "error", or "crash"
FitUnits <- function(data,
                     condition,
                     unit,
                     arm,
                     seed,
                     limit) {
  y <- c("y1", "y2")
  new <- data
  new$y1 <- new$y1 * unit$y1
  new$y2 <- new$y2 * unit$y2
  new$time <- new$time * unit$time
  Fit <- function() {
    start <- proc.time()[["elapsed"]]
    out <- tryCatch(
      expr = {
        fit <- fitVARMxID::FitVARMxID(
          data = new,
          observed = y,
          id = "id",
          time = if (condition$ct) {
            "time"
          } else {
            NULL
          },
          ct = condition$ct,
          error = condition$error,
          center = TRUE,
          ubound = arm$ubound,
          control = fitVARMxID::FitVARMxIDControl(
            seed = seed,
            silent = TRUE,
            ncores = 1,
            scale = arm$scale
          )
        )
        list(fit = fit)
      },
      error = function(e) {
        list(message = conditionMessage(c = e))
      }
    )
    seconds <- proc.time()[["elapsed"]] - start
    c(TakeUnits(fit = out$fit, message = out$message), seconds = seconds)
  }
  run <- Limited(expr = Fit(), limit = limit)
  out <- if (run$status == "done") {
    run$value
  } else {
    c(
      TakeUnits(fit = NULL, message = NA_character_),
      seconds = if (run$status == "limit") {
        limit
      } else {
        NA_real_
      }
    )
  }
  if (run$status != "done") {
    out$failure <- run$status
  }
  if (!is.null(x = out$est)) {
    by <- UnitFactors(
      names = names(x = out$est),
      unit = unit,
      ct = condition$ct
    )
    out$est <- out$est * by
    out$se <- out$se[names(x = out$est)] * by
  }
  # the density of y = s * y* is that of y* over s
  out$m2ll <- out$m2ll - 2 * (
    sum(!is.na(x = data$y1)) * log(x = unit$y1) +
      sum(!is.na(x = data$y2)) * log(x = unit$y2)
  )
  out
}
