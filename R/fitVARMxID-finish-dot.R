.FitVARMxIDFinish <- function(object,
                              bias_correct) {
  # the end of FitVARMxID() and FitVARMxIDSave(), once per call:
  # the small-sample quantities (se = "small", bias_correct = TRUE)
  # of the converged ids, then the warnings
  object$bias_correct <- isTRUE(x = bias_correct)
  small <- identical(x = object$se, y = "small")
  if ((small || object$bias_correct) && any(object$converged)) {
    res <- .FitVARMxIDSmall(
      object = object,
      small = small,
      bias = object$bias_correct
    )
    object$small <- res$small
    if (object$bias_correct) {
      k <- length(x = object$args$observed)
      beta <- coef.varmxid(
        object = object,
        setpoint = FALSE,
        intercept = FALSE,
        obs_intercept = FALSE,
        noise = FALSE,
        error = FALSE
      )
      # NA when the estimate or the corrected estimate is not stable
      object[["bias"]] <- lapply(
        X = names(x = res$bias),
        FUN = function(i) {
          bias <- res$bias[[i]]
          corrected <- matrix(data = beta[[i]], nrow = k) - bias
          ok <- all(is.finite(x = corrected)) &&
            max(
              Mod(z = eigen(x = corrected, only.values = TRUE)$values)
            ) < 1
          if (!ok) {
            bias[] <- NA_real_
          }
          bias
        }
      )
      names(x = object[["bias"]]) <- names(x = res$bias)
      if (!is.null(x = object$diagnostics)) {
        corrected <- rep(x = NA, times = nrow(x = object$diagnostics))
        rows <- match(
          x = names(x = object[["bias"]]),
          table = as.character(x = object$diagnostics$id)
        )
        corrected[rows] <- vapply(
          X = object[["bias"]],
          FUN = function(x) {
            all(is.finite(x = x))
          },
          FUN.VALUE = logical(length = 1)
        )
        object$diagnostics$bias_corrected <- corrected
      }
      if (!all(unlist(x = lapply(X = object[["bias"]], FUN = is.finite)))) {
        warning(
          "The bias correction of `effects` gives `NA` for ids ",
          "with an estimate that is not stable; ",
          "see `converged(fit, details = TRUE)$bias_corrected`.",
          call. = FALSE
        )
      }
    }
  }
  if (!is.null(x = object$diagnostics)) {
    .FitVARMxIDWarn(
      diagnostics = object$diagnostics
    )
  }
  object
}
