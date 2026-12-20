.FitVARMxIDBias <- function(object,
                            bias) {
  # the bias matrices of the ids in `bias`, from the estimates before
  # any correction; NA when the estimate or the corrected estimate
  # is not stable
  k <- length(x = object$args$observed)
  raw <- object
  raw$bias_correct <- FALSE
  raw$output <- raw$output[names(x = bias)]
  raw$converged <- raw$converged[names(x = bias)]
  beta <- coef.varmxid(
    object = raw,
    setpoint = FALSE,
    intercept = FALSE,
    obs_intercept = FALSE,
    noise = FALSE,
    error = FALSE
  )
  out <- lapply(
    X = names(x = bias),
    FUN = function(i) {
      x <- bias[[i]]
      corrected <- matrix(data = beta[[i]], nrow = k) - x
      ok <- all(is.finite(x = corrected)) &&
        .FitVARMxIDBetaIsStable(
          beta = corrected,
          ct = FALSE
        )
      if (!ok) {
        x[] <- NA_real_
      }
      x
    }
  )
  names(x = out) <- names(x = bias)
  out
}
