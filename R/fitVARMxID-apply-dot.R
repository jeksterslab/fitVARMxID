.FitVARMxIDApply <- function(x,
                             fun,
                             ncores,
                             ...) {
  # one dispatcher for lapply, mclapply, and parLapply;
  # one OpenMx thread per worker when ncores > 1
  if (ncores > 1L) {
    # nocov start
    threads <- OpenMx::mxOption(
      key = "Number of Threads"
    )
    on.exit(
      OpenMx::mxOption(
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
      cl <- parallel::makeCluster(ncores)
      on.exit(
        parallel::stopCluster(
          cl = cl
        ),
        add = TRUE
      )
      parallel::clusterEvalQ(
        cl = cl,
        library(OpenMx)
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
  names(out) <- names(x)
  out
}
