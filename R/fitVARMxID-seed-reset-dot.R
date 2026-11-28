.FitVARMxIDSeedReset <- function(seed_old) {
  # restore the caller's .Random.seed
  # (remove it if it did not exist)
  if (is.null(seed_old)) {
    if (
      exists(
        x = ".Random.seed",
        envir = globalenv(),
        inherits = FALSE
      )
    ) {
      rm(
        list = ".Random.seed",
        envir = globalenv()
      )
    }
  } else {
    # nolint start
    assign(
      x = ".Random.seed",
      value = seed_old,
      envir = globalenv()
    )
    # nolint end
  }
  invisible(NULL)
}
