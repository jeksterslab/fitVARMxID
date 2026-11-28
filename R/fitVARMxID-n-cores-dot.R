.FitVARMxIDNCores <- function(ncores,
                              n) {
  if (is.null(ncores)) {
    ncores <- 1L
  } else {
    # cores this process may use:
    # the CPU affinity (for example, a SLURM or cgroup allocation)
    # where available, otherwise all detected cores
    available <- tryCatch(
      length(parallel::mcaffinity()),
      error = function(e) 0L
    )
    if (available < 1L) {
      available <- parallel::detectCores()
    }
    if (is.na(available) || available < 1L) {
      available <- 1L
    }
    ncores <- min(
      as.integer(ncores),
      as.integer(available),
      as.integer(n)
    )
  }
  max(
    1L,
    ncores
  )
}
