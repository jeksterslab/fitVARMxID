.FitVARMxIDCall <- function(x,
                            what,
                            seed,
                            ...) {
  # one fitting pass for one id:
  # the same seed for every id and pass,
  # so the result does not depend on ncores or on the other ids;
  # on error, the id keeps its input
  if (!is.null(x = seed)) {
    set.seed(seed = seed)
  }
  tryCatch(
    expr = what(x, ...),
    error = function(e) {
      x
    }
  )
}
