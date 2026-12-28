.FitVARMxIDSmallFlags <- function(object,
                                  small) {
  # the columns `se_small` and `bias_corrected` of the diagnostics
  # (TRUE, FALSE, or NA for an id that did not converge),
  # and one warning for each, not one per id
  ids <- names(x = object$converged)
  Flag <- function(x) {
    out <- stats::setNames(
      object = rep(x = NA, times = length(x = ids)),
      nm = ids
    )
    out[names(x = x)] <- vapply(
      X = x,
      FUN = function(i) {
        all(is.finite(x = i))
      },
      FUN.VALUE = logical(length = 1)
    )
    out
  }
  if (small) {
    flag <- Flag(x = object[["small"]])
    if (!is.null(x = object$diagnostics)) {
      object$diagnostics$se_small <- unname(
        obj = flag[as.character(x = object$diagnostics$id)]
      )
    }
    if (any(!flag, na.rm = TRUE)) {
      warning(
        "`se = \"small\"` is not available for ",
        sum(!flag, na.rm = TRUE),
        " converged ids (too few complete pairs of time points, ",
        "one pair that determines an estimate, ",
        "or a corrected `effects` that is `NA`): ",
        "their standard errors of `effects` and the `setpoint` ",
        "(or `intercept`) are `NA`; ",
        "see `converged(fit, details = TRUE)$se_small`.",
        call. = FALSE
      )
    }
  }
  if (object$bias_correct) {
    flag <- Flag(x = object[["bias"]])
    if (!is.null(x = object$diagnostics)) {
      object$diagnostics$bias_corrected <- unname(
        obj = flag[as.character(x = object$diagnostics$id)]
      )
    }
    if (any(!flag, na.rm = TRUE)) {
      warning(
        "The bias correction of `effects` gives `NA` for ids ",
        "with an estimate that is not stable; ",
        "see `converged(fit, details = TRUE)$bias_corrected`.",
        call. = FALSE
      )
    }
  }
  object
}
