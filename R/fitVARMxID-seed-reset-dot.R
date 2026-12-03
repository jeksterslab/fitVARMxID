.FitVARMxIDSeedReset <- function(seed_old) {
  # restore the caller's .Random.seed
  # (remove it if it did not exist)
  if (is.null(x = seed_old)) {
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
    # nolint start: object_name_linter. Reason: R's own name .Random.seed.
    assign(
      x = ".Random.seed",
      value = seed_old,
      envir = globalenv()
    )
    # nolint end
  }
  invisible(x = NULL)
}
