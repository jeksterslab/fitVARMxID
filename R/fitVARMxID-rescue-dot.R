.FitVARMxIDRescue <- function(passes,
                              seed,
                              tries,
                              silent,
                              allowed_bounds,
                              control,
                              ncores) {
  # the rescue ladder (control$rescue), after the passes of every id,
  # for the ids that still fail and are not at a boundary solution:
  # peer starts (the median of the converged ids' estimates),
  # then the other optimizer; estimation only, the model is not changed
  ok <- vapply(
    X = passes,
    FUN = function(x) {
      is.list(x = x) && isTRUE(x = x$converged)
    },
    FUN.VALUE = logical(length = 1)
  )
  todo <- vapply(
    X = passes,
    FUN = function(x) {
      is.list(x = x) && inherits(x = x$fit, what = "MxModel") &&
        !isTRUE(x = x$converged) && !isTRUE(x = x$boundary)
    },
    FUN.VALUE = logical(length = 1)
  )
  if (any(todo)) {
    peer <- NULL
    if (any(ok)) {
      est <- lapply(
        X = passes[ok],
        FUN = function(x) {
          OpenMx::omxGetParameters(model = x$fit)
        }
      )
      labels <- Reduce(
        f = intersect,
        x = lapply(X = est, FUN = names)
      )
      est <- do.call(
        what = "rbind",
        args = lapply(
          X = unname(obj = est),
          FUN = function(x) {
            x[labels]
          }
        )
      )
      peer <- apply(
        X = est,
        MARGIN = 2,
        FUN = stats::median
      )
    }
    passes[todo] <- .FitVARMxIDApply(
      x = passes[todo],
      fun = .FitVARMxIDLadder,
      ncores = .FitVARMxIDNCores(
        ncores = ncores,
        n = sum(todo)
      ),
      peer = peer,
      seed = seed,
      tries = tries,
      silent = silent,
      allowed_bounds = allowed_bounds,
      control = control
    )
  }
  passes
}
