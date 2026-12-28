#' Print Method for Object of Class `varmxid`
#'
#' @author Ivan Jacob Agaloos Pesigan
#' @param x an object of class `varmxid`.
#' @param means Logical.
#'   If `means = TRUE`, return the means over the ids.
#'   Otherwise, the function returns the estimates of each id.
#' @param digits Integer indicating the number of decimal places to display.
#' @param ... Other arguments of [coef.varmxid()] (`all`, `ncores`);
#'   any other argument is an error.
#' @inheritParams coef.varmxid
#' @return Prints means or raw estimates
#'   depending on the value of the argument `means`.
#'
#' @method print varmxid
#' @keywords methods
#' @import OpenMx
#' @export
print.varmxid <- function(x,
                          means = FALSE,
                          setpoint = TRUE,
                          intercept = TRUE,
                          effects = TRUE,
                          obs_intercept = TRUE,
                          noise = TRUE,
                          error = TRUE,
                          digits = 4,
                          ...) {
  print.summary.varmxid(
    summary.varmxid(
      object = x,
      means = means,
      setpoint = setpoint,
      intercept = intercept,
      effects = effects,
      obs_intercept = obs_intercept,
      noise = noise,
      error = error,
      digits = digits,
      ...
    )
  )
}

#' Summary Method for Object of Class `varmxid`
#'
#' The estimates in long form, one row per parameter (and id),
#' with the block of each parameter and the observed variables
#' it refers to (see [Parameters()]).
#'
#' @author Ivan Jacob Agaloos Pesigan
#' @param object an object of class `varmxid`.
#' @param means Logical.
#'   If `means = TRUE`, the means of the estimates over the converged ids
#'   (those that are not `NA`), one row per parameter.
#'   Otherwise, one row per id and parameter.
#' @param digits Integer indicating the number of decimal places to display.
#' @param ... Other arguments of [coef.varmxid()] (`all`, `ncores`);
#'   any other argument is an error.
#' @inheritParams coef.varmxid
#' @return A data frame of class `summary.varmxid`
#'   with the columns `id` (if `means = FALSE`),
#'   `block`, `parameter`, `to`, `from`, and `est`;
#'   without rows when no id converged.
#'
#' @method summary varmxid
#' @keywords methods
#' @import OpenMx
#' @export
summary.varmxid <- function(object,
                            means = FALSE,
                            setpoint = TRUE,
                            intercept = TRUE,
                            effects = TRUE,
                            obs_intercept = TRUE,
                            noise = TRUE,
                            error = TRUE,
                            digits = 4,
                            ncores = NULL,
                            ...) {
  .CheckOpenMx()
  convergence <- converged.varmxid(
    object = object,
    prop = FALSE
  )
  converged_prop <- mean(x = convergence)
  # no estimates to show: the convergence and the reasons only
  none <- converged_prop == 0 && !isTRUE(x = list(...)$all)
  if (none) {
    means <- FALSE
  }
  convergence_issues <- NULL
  if (converged_prop < 1) {
    failed <- names(x = convergence[!convergence])
    convergence_issues <- failed
    diagnostics <- object$diagnostics
    if (!is.null(x = diagnostics)) {
      reason <- diagnostics$reason[
        match(x = failed, table = as.character(x = diagnostics$id))
      ]
      convergence_issues <- paste0(
        convergence_issues,
        " (",
        reason,
        ")"
      )
    }
  }
  lookup <- Parameters(
    object = object
  )
  if (none) {
    ids <- character(length = 0)
    est <- matrix(
      data = NA_real_,
      nrow = 0,
      ncol = nrow(x = lookup),
      dimnames = list(NULL, lookup$parameter)
    )
  } else {
    coefs <- coef.varmxid(
      object = object,
      setpoint = setpoint,
      intercept = intercept,
      effects = effects,
      obs_intercept = obs_intercept,
      noise = noise,
      error = error,
      ncores = ncores,
      ...
    )
    ids <- names(x = coefs)
    # without the ids: a name such as `deparse.level` is an argument
    est <- do.call(
      what = "rbind",
      args = unname(obj = coefs)
    )
  }
  rows <- match(
    x = colnames(x = est),
    table = lookup$parameter
  )
  lookup <- lookup[rows, , drop = FALSE]
  if (isTRUE(x = means)) {
    # `NA` for an id without the estimate (`all = TRUE`, or a corrected
    # `effects` that is `NA`) does not count
    means_est <- unname(obj = colMeans(x = est, na.rm = TRUE))
    means_est[is.nan(x = means_est)] <- NA_real_
    out <- data.frame(
      block = lookup$block,
      parameter = lookup$parameter,
      to = lookup$to,
      from = lookup$from,
      est = means_est,
      stringsAsFactors = FALSE
    )
  } else {
    out <- data.frame(
      id = rep(x = ids, times = ncol(x = est)),
      block = rep(x = lookup$block, each = nrow(x = est)),
      parameter = rep(x = lookup$parameter, each = nrow(x = est)),
      to = rep(x = lookup$to, each = nrow(x = est)),
      from = rep(x = lookup$from, each = nrow(x = est)),
      est = c(est),
      stringsAsFactors = FALSE
    )
    out <- out[order(match(x = out$id, table = ids)), , drop = FALSE]
  }
  rownames(x = out) <- NULL
  class(x = out) <- c(
    "summary.varmxid",
    class(x = out)
  )
  attr(x = out, which = "fit") <- object
  attr(x = out, which = "means") <- means
  attr(x = out, which = "digits") <- digits
  attr(x = out, which = "converged_prop") <- converged_prop
  attr(x = out, which = "convergence_issues") <- convergence_issues
  out
}

#' @noRd
#' @keywords internal
#' @exportS3Method print summary.varmxid
print.summary.varmxid <- function(x,
                                  ...) {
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
  base::print(x = object$call)
  cat(sprintf(fmt = "\nConvergence:\n%.1f%%\n", converged_prop * 100))
  if (!is.null(x = convergence_issues)) {
    cat(
      paste0(
        "\nIDs that did not converge (reason):\n",
        paste(
          convergence_issues,
          collapse = " "
        ),
        "\n"
      )
    )
  }
  if (nrow(x = x) == 0) {
    cat("\nNo id converged: no estimates.\n")
  } else if (isTRUE(x = attr(x = x, which = "means"))) {
    cat("\nMeans of the estimated parameters over the ids.\n")
  } else {
    cat("\nEstimated parameters per individual.\n")
  }
  if (nrow(x = x) > 0) {
    out <- as.data.frame(
      x = unclass(x = x),
      stringsAsFactors = FALSE
    )
    out$est <- round(
      x = out$est,
      digits = attr(x = x, which = "digits")
    )
    base::print(
      x = out,
      row.names = FALSE
    )
  }
  invisible(x = x)
}

#' Parameter Estimates
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param object Object of class `varmxid`.
#' @param setpoint Logical.
#'   Include the `setpoint` vector (\eqn{\boldsymbol{\mu}}),
#'   if estimated.
#' @param intercept Logical.
#'   Include the dynamic `intercept` vector (\eqn{\boldsymbol{\alpha}}),
#'   if estimated.
#' @param effects Logical.
#'   Include the `effects` matrix (\eqn{\boldsymbol{\beta}}:
#'   the transition matrix in DT, the drift matrix in CT),
#'   if estimated.
#' @param obs_intercept Logical.
#'   Include the `obs_intercept` vector (\eqn{\boldsymbol{\nu}}),
#'   if estimated.
#' @param noise Logical.
#'   Include the `noise` matrix (\eqn{\boldsymbol{\Psi}}),
#'   if estimated.
#' @param error Logical.
#'   Include the `error` matrix (\eqn{\boldsymbol{\Theta}}),
#'   if estimated.
#' @param all Logical.
#'   If `all = FALSE` (the default), return the converged ids only.
#'   If `all = TRUE`, return every id, in sorted order,
#'   with `NA` (the same names and dimensions) for the ids
#'   that did not converge
#'   (also when no id converged, which is an error with `all = FALSE`).
#' @param ncores Positive integer.
#'   Number of cores to use,
#'   capped as in [FitVARMxID()].
#'   Used only for the model-based standard errors of a fit with
#'   `stable = TRUE`, which are computed numerically;
#'   everything else takes less time than starting the cores.
#' @param ... Not used: any argument here is an error.
#'   For a block switch of fitVARMxID 1.0
#'   (`mu`, `alpha`, `beta`, `nu`, `psi`, `theta`) or `robust`,
#'   removed in 1.1.0, the error names its replacement.
#' @return Returns a list of vectors of parameter estimates,
#'   named by id.
#'   For a fit with `bias_correct = TRUE`,
#'   `effects` are the corrected estimates.
#'
#' @method coef varmxid
#' @keywords methods
#' @import OpenMx
#' @export
coef.varmxid <- function(object,
                         setpoint = TRUE,
                         intercept = TRUE,
                         effects = TRUE,
                         obs_intercept = TRUE,
                         noise = TRUE,
                         error = TRUE,
                         all = FALSE,
                         ncores = NULL,
                         ...) {
  .CheckOpenMx()
  if (!isTRUE(x = all)) {
    .CheckConverged(
      object = object
    )
  }
  args <- .FitVARMxIDMethodArgs(
    object = object,
    dots = list(...),
    blocks = list(
      setpoint = setpoint,
      intercept = intercept,
      effects = effects,
      obs_intercept = obs_intercept,
      noise = noise,
      error = error
    )
  )
  fit <- object$output[object$converged]
  parnames <- .FitVARMxIDParnames(
    object = object
  )
  idx <- .FitVARMxIDParIdx(
    parnames = parnames,
    mu = args$mu,
    alpha = args$alpha,
    beta = args$beta,
    nu = args$nu,
    psi = args$psi,
    theta = args$theta
  )
  if (.FitVARMxIDIsOLS(object = object)) {
    out <- lapply(
      X = fit,
      FUN = function(i) {
        i$coef[idx]
      }
    )
  } else {
    # the value of the algebra at the estimates, stored by the last run
    out <- lapply(
      X = fit,
      FUN = function(i) {
        stats::setNames(
          object = c(i@algebras$parameter_vec@result)[idx],
          nm = parnames[idx]
        )
      }
    )
  }
  if (isTRUE(x = object$bias_correct) && !is.null(x = object[["bias"]])) {
    # bias_correct = TRUE: the corrected `effects` (NA if not stable)
    out <- lapply(
      X = stats::setNames(object = names(x = out), nm = names(x = out)),
      FUN = function(i) {
        x <- out[[i]]
        bias <- object[["bias"]][[i]]
        hit <- regmatches(
          x = names(x = x),
          m = regexec(
            pattern = "^beta\\[([0-9]+),([0-9]+)\\]$",
            text = names(x = x)
          )
        )
        for (j in which(x = lengths(x = hit) == 3)) {
          x[j] <- x[j] - bias[
            as.integer(x = hit[[j]][2]),
            as.integer(x = hit[[j]][3])
          ]
        }
        x
      }
    )
  }
  if (isTRUE(x = all)) {
    out <- .FitVARMxIDAlign(
      x = out,
      ids = names(x = object$output),
      template = stats::setNames(
        object = rep(x = NA_real_, times = length(x = idx)),
        nm = parnames[idx]
      )
    )
  }
  out
}

#' Sampling Covariance Matrix of the Parameter Estimates
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param se Character string.
#'   The sampling covariance matrix:
#'   `"model"`, the inverse of the information matrix
#'   (for the variances and covariances, by the delta method),
#'   or `"small"`, the small-sample sandwich
#'   (see the argument `se` of [FitVARMxID()];
#'   available when the fit has `se = "small"`).
#'   `NULL` (the default) uses the `se` of the fit.
#' @param sqrt Logical.
#'   If `sqrt = TRUE`, return the standard errors
#'   (the square roots of the diagonals) instead of the matrices.
#' @inheritParams coef.varmxid
#' @return Returns a list of sampling variance-covariance matrices,
#'   or of vectors of standard errors if `sqrt = TRUE`, named by id.
#'   For a fit with `bias_correct = TRUE`,
#'   `se = "small"` gives those of the corrected `effects`
#'   that `coef()` returns,
#'   and `se = "model"` those of the uncorrected estimates.
#'
#' @method vcov varmxid
#' @keywords methods
#' @import OpenMx
#' @export
vcov.varmxid <- function(object,
                         setpoint = TRUE,
                         intercept = TRUE,
                         effects = TRUE,
                         obs_intercept = TRUE,
                         noise = TRUE,
                         error = TRUE,
                         se = NULL,
                         sqrt = FALSE,
                         all = FALSE,
                         ncores = NULL,
                         ...) {
  .CheckOpenMx()
  if (!isTRUE(x = all)) {
    .CheckConverged(
      object = object
    )
  }
  args <- .FitVARMxIDMethodArgs(
    object = object,
    dots = list(...),
    blocks = list(
      setpoint = setpoint,
      intercept = intercept,
      effects = effects,
      obs_intercept = obs_intercept,
      noise = noise,
      error = error
    ),
    se = se,
    sqrt = sqrt
  )
  fit <- object$output[object$converged]
  parnames <- .FitVARMxIDParnames(
    object = object
  )
  idx <- .FitVARMxIDParIdx(
    parnames = parnames,
    mu = args$mu,
    alpha = args$alpha,
    beta = args$beta,
    nu = args$nu,
    psi = args$psi,
    theta = args$theta
  )
  if (identical(x = args$se, y = "small") && is.null(x = object$small)) {
    stop(
      "`se = \"small\"` needs a fit with `se = \"small\"`."
    )
  }
  # the workers get only what they use, not the whole fit object
  small <- if (identical(x = args$se, y = "small")) {
    object$small[names(x = fit)]
  } else {
    NULL
  }
  ols <- .FitVARMxIDIsOLS(object = object)
  sqrt <- args$sqrt
  foo <- function(i) {
    if (!is.null(x = small)) {
      out <- small[[i]][parnames[idx], parnames[idx], drop = FALSE]
    } else if (ols) {
      out <- fit[[i]]$vcov[idx, idx, drop = FALSE]
    } else {
      out <- .FitVARMxIDVCov(
        model = fit[[i]],
        idx = idx,
        parnames = parnames
      )
    }
    if (sqrt) {
      out <- base::sqrt(x = diag(x = out))
    }
    out
  }
  out <- .FitVARMxIDApply(
    x = names(x = fit),
    fun = foo,
    # the closed form takes less time than starting a worker
    ncores = .FitVARMxIDNCores(
      ncores = if (isTRUE(x = object$args$stable) && is.null(x = small)) {
        ncores
      } else {
        NULL
      },
      n = length(x = fit)
    )
  )
  names(x = out) <- names(x = fit)
  if (isTRUE(x = all)) {
    template <- matrix(
      data = NA_real_,
      nrow = length(x = idx),
      ncol = length(x = idx),
      dimnames = list(parnames[idx], parnames[idx])
    )
    if (sqrt) {
      template <- diag(x = template)
      names(x = template) <- parnames[idx]
    }
    out <- .FitVARMxIDAlign(
      x = out,
      ids = names(x = object$output),
      template = template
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
  UseMethod(generic = "converged")
}

#' @rdname converged
#' @param prop Logical.
#'   If `prop = FALSE`, a named logical vector indicating,
#'   for each individual fit, whether the convergence criteria are met.
#'   If `prop = TRUE`, the proportion of cases that converged.
#'
#' @param details Logical.
#'   If `details = TRUE`, the diagnostics of every id
#'   (`object$diagnostics`; see [FitVARMxID()]) instead.
#'
#' @return For the `varmxid` method:
#'   If `prop = FALSE`, a named logical vector indicating,
#'   for each individual fit, whether the convergence criteria are met.
#'   If `prop = TRUE`, the proportion of cases that converged.
#'   If `details = TRUE`, a data frame with one row per id:
#'   the `id` and the number of observed variables (`k`),
#'   the data (`n_time`, `n_complete`),
#'   the fit (`status_code`, `minus2ll`, `max_abs_grad`, `hessian_pd`,
#'   `vcov_eigen_ratio`, `admissible`),
#'   the estimates (`at_bounds`, `var_at_bound`, `var_near_zero`,
#'   `psi_eigen_min`, `theta_eigen_min`, `stationary`),
#'   the fitting (`step`, `criterion`, `boundary`, `seconds`),
#'   and the outcome (`reason`, `message`, `converged`);
#'   with `se = "small"` or `bias_correct = TRUE`, also
#'   `se_small` and `bias_corrected`: whether these are available.
#'
#' @method converged varmxid
#' @import OpenMx
#' @export
converged.varmxid <- function(object,
                              prop = FALSE,
                              details = FALSE,
                              ...) {
  if (isTRUE(x = details)) {
    if (is.null(x = object$diagnostics)) {
      stop(
        "The fit has no diagnostics (fitted before fitVARMxID 1.1.0)."
      )
    }
    out <- object$diagnostics
  } else {
    out <- object$converged
    if (isTRUE(x = prop)) {
      out <- mean(x = out)
    }
  }
  out
}

#' Confidence Intervals for the Parameter Estimates
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @inheritParams vcov.varmxid
#' @param parm Character or integer vector.
#'   Names (as in `coef()`) or positions of the parameters.
#'   `NULL` (the default) gives every parameter
#'   of the blocks selected below.
#' @param level The confidence level, a number between 0 and 1.
#' @return Returns a list of matrices, named by id,
#'   with one row per parameter and the columns
#'   `est` (the estimate), `se` (its standard error),
#'   `z` (the test statistic `est / se`),
#'   `p` (its two-sided p-value for a parameter of zero),
#'   and the limits of the Wald interval,
#'   named by their percentages (`2.5%` and `97.5%` for `level = 0.95`).
#'   For a variance, zero is on the boundary of the parameter space:
#'   `z` and `p` are not a valid test of a zero variance.
#'   Everything is in the units of the data
#'   (see the section Units of [FitVARMxID()]).
#'
#' @method confint varmxid
#' @keywords methods
#' @export
confint.varmxid <- function(object,
                            parm = NULL,
                            level = 0.95,
                            setpoint = TRUE,
                            intercept = TRUE,
                            effects = TRUE,
                            obs_intercept = TRUE,
                            noise = TRUE,
                            error = TRUE,
                            se = NULL,
                            all = FALSE,
                            ncores = NULL,
                            ...) {
  ok <- is.numeric(x = level) && length(x = level) == 1 &&
    isTRUE(x = level > 0 && level < 1)
  if (!ok) {
    stop(
      "`level` must be a number between 0 and 1."
    )
  }
  # without a converged id, `all = TRUE` gives `NA` for every id
  none <- isTRUE(x = all) && !any(object$converged)
  coefs <- coef.varmxid(
    object = object,
    all = none,
    setpoint = setpoint,
    intercept = intercept,
    effects = effects,
    obs_intercept = obs_intercept,
    noise = noise,
    error = error,
    ncores = ncores,
    ...
  )
  names_parm <- names(x = coefs[[1]])
  if (is.null(x = parm)) {
    parm <- names_parm
  } else {
    bad <- if (is.character(x = parm)) {
      setdiff(x = parm, y = names_parm)
    } else {
      setdiff(x = parm, y = seq_along(along.with = names_parm))
    }
    if (length(x = bad) > 0) {
      stop(
        "`parm` is not in the estimates: ",
        paste0(bad, collapse = ", "),
        "."
      )
    }
    if (!is.character(x = parm)) {
      parm <- names_parm[parm]
    }
  }
  ses <- vcov.varmxid(
    object = object,
    setpoint = setpoint,
    intercept = intercept,
    effects = effects,
    obs_intercept = obs_intercept,
    noise = noise,
    error = error,
    se = se,
    sqrt = TRUE,
    all = none,
    ncores = ncores
  )
  out <- lapply(
    X = seq_along(along.with = coefs),
    FUN = function(i) {
      .CIWald(
        est = coefs[[i]][parm],
        se = ses[[i]][parm],
        theta = 0,
        alpha = 1 - level,
        z = TRUE,
        test = FALSE
      )
    }
  )
  names(x = out) <- names(x = coefs)
  if (isTRUE(x = all)) {
    out <- .FitVARMxIDAlign(
      x = out,
      ids = names(x = object$output)
    )
  }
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
                         setpoint = TRUE,
                         intercept = TRUE,
                         effects = TRUE,
                         obs_intercept = TRUE,
                         noise = TRUE,
                         error = TRUE,
                         se = NULL,
                         drop = NULL,
                         ncores = NULL,
                         ...) {
  .PlotCoefForest(
    x = confint.varmxid(
      object = x,
      parm = NULL,
      level = level,
      setpoint = setpoint,
      intercept = intercept,
      effects = effects,
      obs_intercept = obs_intercept,
      noise = noise,
      error = error,
      se = se,
      ncores = ncores,
      ...
    ),
    drop = drop
  )
}
