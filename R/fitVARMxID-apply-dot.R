.FitVARMxIDApply <- function(x,
                             fun,
                             ncores,
                             ...) {
  # one dispatcher for lapply, mclapply, and parLapply;
  # one OpenMx thread per worker when ncores > 1;
  # the Hessian step size is set for the call and restored after it
  step <- .FitVARMxIDHessianStep()
  on.exit(
    expr = .FitVARMxIDHessianStep(
      value = step
    ),
    add = TRUE
  )
  if (ncores > 1L) {
    # nocov start
    threads <- OpenMx::mxOption(
      key = "Number of Threads"
    )
    on.exit(
      expr = OpenMx::mxOption(
        key = "Number of Threads",
        value = threads
      ),
      add = TRUE
    )
    OpenMx::mxOption(
      key = "Number of Threads",
      value = 1
    )
    if (.FitVARMxIDFork()) {
      out <- parallel::mclapply(
        X = x,
        FUN = fun,
        ...,
        mc.cores = ncores,
        mc.preschedule = FALSE
      )
    } else {
      cl <- parallel::makeCluster(spec = ncores)
      on.exit(
        expr = parallel::stopCluster(
          cl = cl
        ),
        add = TRUE
      )
      parallel::clusterEvalQ(
        cl = cl,
        # nolint start: undesirable_function_linter. Reason: OpenMx must be
        # attached on the workers.
        expr = library(package = OpenMx)
        # nolint end
      )
      parallel::clusterCall(
        cl = cl,
        fun = .FitVARMxIDHessianStep
      )
      # a new R session has the default options of OpenMx
      parallel::clusterCall(
        cl = cl,
        fun = .FitVARMxIDWorker,
        optimizer = OpenMx::mxOption(key = "Default optimizer")
      )
      out <- parallel::parLapply(
        cl = cl,
        X = x,
        fun = fun,
        ...
      )
    }
    # nocov end
  } else {
    out <- lapply(
      X = x,
      FUN = fun,
      ...
    )
  }
  names(x = out) <- names(x = x)
  out
}
