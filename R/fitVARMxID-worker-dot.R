.FitVARMxIDWorker <- function(optimizer) {
  # the OpenMx options of a new (PSOCK) worker:
  # one thread and the optimizer of the caller
  OpenMx::mxOption(
    key = "Number of Threads",
    value = 1
  )
  OpenMx::mxOption(
    key = "Default optimizer",
    value = optimizer
  )
  invisible(x = NULL)
}
