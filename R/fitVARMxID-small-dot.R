.FitVARMxIDSmall <- function(object,
                             small,
                             bias,
                             ids) {
  # the small-sample quantities of the converged ids `ids`, once per call
  # after the fit (see .FitVARMxIDSmallID()):
  # `small`: a list of sampling covariance matrices (se = "small"),
  # `bias`: a list of bias matrices of `effects` (bias_correct = TRUE)
  args <- object$args
  parnames <- .FitVARMxIDParnames(
    object = object
  )
  idx <- seq_along(along.with = parnames)
  ols <- .FitVARMxIDIsOLS(object = object)
  res <- .FitVARMxIDApply(
    x = ids,
    fun = function(i) {
      vcov <- NULL
      # an error (no model-based covariance matrix, a singular matrix)
      # marks this id only
      tryCatch(
        expr = {
          vcov <- if (!isTRUE(x = small)) {
            NULL
          } else if (ols) {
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
        error = function(e) {
          k <- length(x = args$observed)
          if (is.null(x = vcov)) {
            vcov <- matrix(
              data = NA_real_,
              nrow = length(x = parnames),
              ncol = length(x = parnames),
              dimnames = list(parnames, parnames)
            )
          }
          list(
            small = if (isTRUE(x = small)) {
              .FitVARMxIDSmallNA(
                vcov = vcov
              )
            },
            bias = if (isTRUE(x = bias)) {
              matrix(data = NA_real_, nrow = k, ncol = k)
            }
          )
        }
      )
    },
    ncores = .FitVARMxIDNCores(
      # the closed-form covariance matrix takes less time than a worker
      ncores = if (isTRUE(x = args$stable)) {
        args$ncores
      } else {
        NULL
      },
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
