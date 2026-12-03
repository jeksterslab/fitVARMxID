.FitVARMxIDNCores <- function(ncores,
                              n) {
  if (is.null(x = ncores)) {
    ncores <- 1L
  } else {
    # cores this process may use:
    # the CPU affinity (for example, a SLURM or cgroup allocation)
    # where available, otherwise all detected cores
    available <- tryCatch(
      expr = length(x = parallel::mcaffinity()),
      error = function(e) {
        0L
      }
    )
    if (available < 1L) {
      available <- parallel::detectCores()
    }
    if (is.na(x = available) || available < 1L) {
      available <- 1L
    }
    ncores <- min(
      as.integer(x = ncores),
      as.integer(x = available),
      as.integer(x = n)
    )
  }
  max(
    1L,
    ncores
  )
}
