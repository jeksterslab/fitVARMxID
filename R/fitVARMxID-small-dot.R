.FitVARMxIDSmall <- function(object,
                             small,
                             bias) {
  # the small-sample quantities of every converged id, once per call
  # after the fit (see .FitVARMxIDSmallID()):
  # `small`: a list of sampling covariance matrices (se = "small"),
  # `bias`: a list of bias matrices of `effects` (bias_correct = TRUE)
  args <- object$args
  ids <- names(x = object$converged)[object$converged]
  parnames <- .FitVARMxIDParnames(
    object = object
  )
  idx <- seq_along(along.with = parnames)
  ols <- .FitVARMxIDIsOLS(object = object)
  res <- .FitVARMxIDApply(
    x = ids,
    fun = function(i) {
      vcov <- if (ols) {
        object$output[[i]]$vcov
      } else {
        .FitVARMxIDVCov(
          model = object$output[[i]],
          idx = idx,
          parnames = parnames
        )
      }
      .FitVARMxIDSmallID(
        model = object$model[[i]],
        observed = args$observed,
        center = args$center,
        vcov = vcov,
        small = small,
        bias = bias
      )
    },
    ncores = .FitVARMxIDNCores(
      ncores = args$ncores,
      n = length(x = ids)
    )
  )
  names(x = res) <- ids
  list(
    small = if (isTRUE(x = small)) {
      lapply(
        X = res,
        FUN = function(x) {
          x$small
        }
      )
    },
    bias = if (isTRUE(x = bias)) {
      lapply(
        X = res,
        FUN = function(x) {
          x$bias
        }
      )
    }
  )
}
