#' Print Method for Object of Class `varmxid`
#'
#' @author Ivan Jacob Agaloos Pesigan
#' @param x an object of class `varmxid`.
#' @param means Logical.
#'   If `means = TRUE`, return means.
#'   Otherwise, the function returns raw estimates.
#' @param digits Integer indicating the number of decimal places to display.
#' @param ... further arguments.
#' @inheritParams coef.varmxid
#' @return Prints means or raw estimates
#'   depending the the value of the argument `means`.
#'
#' @method print varmxid
#' @keywords methods
#' @import OpenMx
#' @export
print.varmxid <- function(x,
                          means = FALSE,
                          mu = TRUE,
                          alpha = TRUE,
                          beta = TRUE,
                          nu = TRUE,
                          psi = TRUE,
                          theta = TRUE,
                          digits = 4,
                          ...) {
  print.summary.varmxid(
    summary.varmxid(
      object = x,
      means = means,
      mu = mu,
      alpha = alpha,
      beta = beta,
      nu = nu,
      psi = psi,
      theta = theta,
      digits = digits
    )
  )
}

#' Summary Method for Object of Class `varmxid`
#'
#' @author Ivan Jacob Agaloos Pesigan
#' @param object an object of class `varmxid`.
#' @param means Logical.
#'   If `means = TRUE`, return means.
#'   Otherwise, the function returns raw estimates.
#' @param digits Integer indicating the number of decimal places to display.
#' @param ... further arguments.
#' @inheritParams coef.varmxid
#' @return Returns means or raw estimates
#'   depending the the value of the argument `means`.
#'
#' @method summary varmxid
#' @keywords methods
#' @import OpenMx
#' @export
summary.varmxid <- function(object,
                            means = FALSE,
                            mu = TRUE,
                            alpha = TRUE,
                            beta = TRUE,
                            nu = TRUE,
                            psi = TRUE,
                            theta = TRUE,
                            digits = 4,
                            ncores = NULL,
                            ...) {
  .CheckOpenMx()
  convergence <- converged.varmxid(
    object = object,
    prop = FALSE
  )
  converged_prop <- mean(convergence)
  if (converged_prop < 1) {
    convergence_issues <- names(
      convergence[!convergence]
    )
    convergence_issues <- sub(
      pattern = "^(CTVAR_ID|DTVAR_ID)",
      replacement = "",
      x = convergence_issues
    )
  } else {
    convergence_issues <- NULL
  }
  out <- do.call(
    what = "rbind",
    args = coef.varmxid(
      object = object,
      mu = mu,
      alpha = alpha,
      beta = beta,
      nu = nu,
      psi = psi,
      theta = theta,
      ncores = ncores
    )
  )
  if (isTRUE(means)) {
    out <- colMeans(out)
  }
  print_summary <- round(
    x = out,
    digits = digits
  )
  class(out) <- c(
    "summary.varmxid",
    class(out)
  )
  attr(out, "fit") <- object
  attr(out, "means") <- means
  attr(out, "mu") <- mu
  attr(out, "alpha") <- alpha
  attr(out, "beta") <- beta
  attr(out, "nu") <- nu
  attr(out, "psi") <- psi
  attr(out, "theta") <- theta
  attr(out, "digits") <- digits
  attr(out, "converged_prop") <- converged_prop
  attr(out, "convergence_issues") <- convergence_issues
  attr(out, "print_summary") <- print_summary
  out
}

#' @noRd
#' @keywords internal
#' @exportS3Method print summary.varmxid
print.summary.varmxid <- function(x,
                                  ...) {
  print_summary <- attr(
    x = x,
    which = "print_summary"
  )
  means <- attr(
    x = x,
    which = "means"
  )
  object <- attr(
    x = x,
    which = "fit"
  )
  converged_prop <- attr(
    x = x,
    which = "converged_prop"
  )
  convergence_issues <- attr(
    x = x,
    which = "convergence_issues"
  )
  cat("Call:\n")
  base::print(object$call)
  cat(sprintf("\nConvergence:\n%.1f%%\n", converged_prop * 100))
  if (isFALSE(is.null(convergence_issues))) {
    convergence_issues <- paste(
      convergence_issues,
      collapse = " "
    )
    cat(
      paste0(
        "\nCases with the following IDs did not converge:\n",
        convergence_issues,
        "\n"
      )
    )
  }
  if (isTRUE(means)) {
    cat("\nMeans of the estimated paramaters per individual.\n")
  } else {
    cat("\nEstimated paramaters per individual.\n")
  }
  print(print_summary)
  invisible(x)
}

#' Parameter Estimates
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param object Object of class `varmxid`.
#' @param mu Logical.
#'   If `mu = TRUE`,
#'   include estimates of the `mu` vector, if available.
#'   If `mu = FALSE`,
#'   exclude estimates of the `mu` vector.
#' @param alpha Logical.
#'   If `alpha = TRUE`,
#'   include estimates of the `alpha` vector, if available.
#'   If `alpha = FALSE`,
#'   exclude estimates of the `alpha` vector.
#' @param beta Logical.
#'   If `beta = TRUE`,
#'   include estimates of the `beta` matrix, if available.
#'   If `beta = FALSE`,
#'   exclude estimates of the `beta` matrix.
#' @param nu Logical.
#'   If `nu = TRUE`,
#'   include estimates of the `nu` vector, if available.
#'   If `nu = FALSE`,
#'   exclude estimates of the `nu` vector.
#' @param psi Logical.
#'   If `psi = TRUE`,
#'   include estimates of the `psi` matrix, if available.
#'   If `psi = FALSE`,
#'   exclude estimates of the `psi` matrix.
#' @param theta Logical.
#'   If `theta = TRUE`,
#'   include estimates of the `theta` matrix, if available.
#'   If `theta = FALSE`,
#'   exclude estimates of the `theta` matrix.
#' @param ncores Positive integer.
#'   Number of cores to use,
#'   capped as in [FitVARMxID()].
#' @param ... additional arguments.
#' @return Returns a list of vectors of parameter estimates.
#'
#' @method coef varmxid
#' @keywords methods
#' @import OpenMx
#' @export
coef.varmxid <- function(object,
                         mu = TRUE,
                         alpha = TRUE,
                         beta = TRUE,
                         nu = TRUE,
                         psi = TRUE,
                         theta = TRUE,
                         ncores = NULL,
                         ...) {
  .CheckOpenMx()
  .CheckConverged(
    object = object
  )
  fit <- object$output[object$converged]
  if (.FitVARMxIDIsOLS(object)) {
    parnames <- names(fit[[1]]$coef)
  } else {
    coefs <- OpenMx::mxEvalByName(
      name = "parameter_vec",
      model = fit[[1]],
      compute = TRUE
    )
    parnames <- rownames(
      coefs
    )
  }
  idx <- .FitVARMxIDParIdx(
    parnames = parnames,
    mu = mu,
    alpha = alpha,
    beta = beta,
    nu = nu,
    psi = psi,
    theta = theta
  )
  if (.FitVARMxIDIsOLS(object)) {
    # nolint start
    return(
      lapply(
        X = fit,
        FUN = function(i) {
          i$coef[idx]
        }
      )
    )
    # nolint end
  }
  ncores <- .FitVARMxIDNCores(
    ncores = ncores,
    n = length(fit)
  )
  foo <- function(i) {
    out <- OpenMx::mxEvalByName(
      name = "parameter_vec",
      model = i,
      compute = TRUE
    )
    out <- c(out[idx])
    names(out) <- parnames[idx]
    out
  }
  .FitVARMxIDApply(
    x = fit,
    fun = foo,
    ncores = ncores
  )
}

#' Sampling Covariance Matrix of the Parameter Estimates
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param robust Logical.
#'   If `TRUE`, use robust (sandwich) sampling variance-covariance matrix.
#'   If `FALSE`, use normal theory sampling variance-covariance matrix.
#' @param se Logical.
#'   Option to return standard errors.
#'   Default value is `FALSE`.
#' @inheritParams coef.varmxid
#' @param ... additional arguments.
#' @return Returns a list of sampling variance-covariance matrices.
#'
#' @method vcov varmxid
#' @keywords methods
#' @import OpenMx
#' @export
vcov.varmxid <- function(object,
                         mu = TRUE,
                         alpha = TRUE,
                         beta = TRUE,
                         nu = TRUE,
                         psi = TRUE,
                         theta = TRUE,
                         robust = FALSE,
                         se = FALSE,
                         ncores = NULL,
                         ...) {
  .CheckOpenMx()
  .CheckConverged(
    object = object
  )
  fit <- object$output[object$converged]
  if (.FitVARMxIDIsOLS(object)) {
    parnames <- names(fit[[1]]$coef)
  } else {
    coefs <- OpenMx::mxEvalByName(
      name = "parameter_vec",
      model = fit[[1]],
      compute = TRUE
    )
    parnames <- rownames(
      coefs
    )
  }
  idx <- .FitVARMxIDParIdx(
    parnames = parnames,
    mu = mu,
    alpha = alpha,
    beta = beta,
    nu = nu,
    psi = psi,
    theta = theta
  )
  ncores <- .FitVARMxIDNCores(
    ncores = ncores,
    n = length(fit)
  )
  # pair robust covariance matrices with fits by id, not by position
  if (isTRUE(robust) && !is.null(object$robust)) {
    sandwich <- object$robust[names(fit)]
  } else {
    sandwich <- vector(
      mode = "list",
      length = length(fit)
    )
  }
  names(sandwich) <- names(fit)
  foo <- function(i) {
    if (.FitVARMxIDIsOLS(object)) {
      # closed form; the robust matrix is always stored
      if (isTRUE(robust)) {
        out <- fit[[i]]$vcov_robust
      } else {
        out <- fit[[i]]$vcov
      }
      out[idx, idx, drop = FALSE]
    } else {
      .FitVARMxIDVCov(
        model = fit[[i]],
        sandwich = sandwich[[i]],
        robust = robust,
        idx = idx,
        parnames = parnames
      )
    }
  }
  out <- .FitVARMxIDApply(
    x = seq_along(fit),
    fun = foo,
    ncores = ncores
  )
  names(out) <- names(fit)
  if (isTRUE(robust)) {
    failed <- vapply(
      X = out,
      FUN = function(i) {
        length(i) > 0 && all(is.na(i))
      },
      FUN.VALUE = logical(1)
    )
    if (any(failed)) {
      warning(
        "Robust standard errors are not available for ",
        "the following ids (NA): ",
        paste(
          names(out)[failed],
          collapse = ", "
        ),
        "."
      )
    }
  }
  if (se) {
    out <- lapply(
      X = out,
      FUN = function(i) {
        sqrt(diag(i))
      }
    )
  }
  out
}

#' Check Model Convergence
#'
#' Determines whether each fitted \pkg{OpenMx} model in a `varmxid` object
#' meets convergence criteria based on (a) acceptable optimizer status and
#' gradient size, (b) a positive-definite Hessian, and (c) parameters not being
#' at their bounds.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param object A fit object.
#' @param ... Passed to and/or used by methods.
#'
#' @keywords methods
#' @import OpenMx
#' @export
converged <- function(object,
                      ...) {
  UseMethod("converged")
}

#' @rdname converged
#' @param prop Logical.
#'   If `prop = FALSE`, a named logical vector indicating,
#'   for each individual fit, whether the convergence criteria are met.
#'   If `prop = TRUE`, the proportion of cases that converged.
#'
#' @return For the `varmxid` method:
#'   If `prop = FALSE`, a named logical vector indicating,
#'   for each individual fit, whether the convergence criteria are met.
#'   If `prop = TRUE`, the proportion of cases that converged.
#'
#' @method converged varmxid
#' @import OpenMx
#' @export
converged.varmxid <- function(object,
                              prop = FALSE,
                              ...) {
  converged <- object$converged
  if (isTRUE(prop)) {
    converged <- mean(converged)
  }
  converged
}

#' Confidence Intervals for the Parameter Estimates
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @inheritParams vcov.varmxid
#' @param parm Argument not used.
#' @param level the confidence level required.
#' @return Returns list of matrices of confidence intervals.
#'
#' @method confint varmxid
#' @keywords methods
#' @export
confint.varmxid <- function(object,
                            parm = NULL, # argument not used
                            level = 0.95,
                            mu = TRUE,
                            alpha = TRUE,
                            beta = TRUE,
                            nu = TRUE,
                            psi = TRUE,
                            theta = TRUE,
                            robust = FALSE,
                            ncores = NULL,
                            ...) {
  coefs <- coef.varmxid(
    object = object,
    mu = mu,
    alpha = alpha,
    beta = beta,
    nu = nu,
    psi = psi,
    theta = theta,
    ncores = ncores
  )
  ses <- vcov.varmxid(
    object = object,
    mu = mu,
    alpha = alpha,
    beta = beta,
    nu = nu,
    psi = psi,
    theta = theta,
    robust = robust,
    se = TRUE,
    ncores = ncores
  )
  ncores <- .FitVARMxIDNCores(
    ncores = ncores,
    n = length(coefs)
  )
  out <- .FitVARMxIDApply(
    x = seq_along(coefs),
    fun = function(i) {
      .CIWald(
        est = coefs[[i]],
        se = ses[[i]],
        theta = 0,
        alpha = 1 - level,
        z = TRUE,
        test = FALSE
      )
    },
    ncores = ncores
  )
  names(out) <- names(coefs)
  out
}

#' Plot Method for an Object of Class `varmxid`
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param x Object of class `varmxid`.
#' @param drop Optional vector of unique IDs to drop.
#' @inheritParams confint.varmxid
#'
#' @return Displays plots of point estimates and confidence intervals.
#'
#' @method plot varmxid
#' @keywords methods
#' @export
plot.varmxid <- function(x,
                         level = 0.95,
                         mu = TRUE,
                         alpha = TRUE,
                         beta = TRUE,
                         nu = TRUE,
                         psi = TRUE,
                         theta = TRUE,
                         robust = FALSE,
                         drop = NULL,
                         ncores = NULL,
                         ...) {
  .PlotCoefForest(
    x = confint.varmxid(
      object = x,
      parm = NULL,
      level = level,
      mu = mu,
      alpha = alpha,
      beta = beta,
      nu = nu,
      psi = psi,
      theta = theta,
      robust = robust,
      ncores = ncores
    ),
    drop = drop
  )
}
