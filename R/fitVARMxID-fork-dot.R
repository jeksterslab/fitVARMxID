.FitVARMxIDFork <- function() {
  # forked workers (parallel::mclapply) on Linux and macOS,
  # a PSOCK cluster elsewhere (Windows)
  Sys.info()[["sysname"]] %in% c(
    "Darwin",
    "Linux"
  )
}
