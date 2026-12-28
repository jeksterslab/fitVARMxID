.FitVARMxIDFinish <- function(object,
                              bias_correct,
                              ids = names(x = object$converged)) {
  # the end of FitVARMxID(), FitVARMxIDSave(), and Refit(), once per call:
  # the small-sample quantities (se = "small", bias_correct = TRUE)
  # of the ids that converged, then the warnings.
  # `ids`: the ids with a new fit; the others keep their quantities
  object$bias_correct <- isTRUE(x = bias_correct)
  small <- identical(x = object$se, y = "small")
  if (small || object$bias_correct) {
    all_ids <- names(x = object$converged)[object$converged]
    new <- intersect(x = all_ids, y = ids)
    old <- setdiff(x = all_ids, y = new)
    res <- list()
    if (length(x = new) > 0) {
      res <- .FitVARMxIDSmall(
        object = object,
        small = small,
        bias = object$bias_correct,
        ids = new
      )
    }
    if (small) {
      object[["small"]] <- c(object[["small"]][old], res$small)[all_ids]
    }
    if (object$bias_correct) {
      bias <- res$bias
      if (length(x = new) > 0) {
        bias <- .FitVARMxIDBias(
          object = object,
          bias = bias
        )
      }
      object[["bias"]] <- c(object[["bias"]][old], bias)[all_ids]
      if (small) {
        # an NA corrected `effects` has no standard errors
        for (i in names(x = bias)) {
          if (!all(is.finite(x = bias[[i]]))) {
            object[["small"]][[i]] <- .FitVARMxIDSmallNA(
              vcov = object[["small"]][[i]],
              pattern = "^beta\\["
            )
          }
        }
      }
    }
    object <- .FitVARMxIDSmallFlags(
      object = object,
      small = small
    )
  }
  if (!is.null(x = object$diagnostics)) {
    .FitVARMxIDWarn(
      diagnostics = object$diagnostics
    )
  }
  object
}
