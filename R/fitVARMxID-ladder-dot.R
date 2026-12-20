.FitVARMxIDLadder <- function(x,
                              peer,
                              seed,
                              tries,
                              silent,
                              allowed_bounds,
                              control) {
  # the rescue ladder for one id (`x`: its result of the passes);
  # the fit is replaced only by a fit that meets the criteria
  time0 <- proc.time()[["elapsed"]]
  fit <- x$fit
  NeedsRescue <- function(m) {
    .MxHelperNeedsRescue(
      model = m,
      grad_tol = control$grad_tol,
      nd_tol = control$nd_tol,
      ok_codes = control$ok_codes,
      require_finite_fit = control$require_finite_fit,
      hess_tol_abs = control$hess_tol_abs,
      hess_tol_rel = control$hess_tol_rel,
      check_condition = control$check_condition,
      cond_max = control$cond_max,
      abs_bnd_tol = control$abs_bnd_tol,
      rel_bnd_tol = control$rel_bnd_tol,
      allowed_bounds = allowed_bounds
    )
  }
  Try <- function(m) {
    .FitVARMxIDCall(
      x = m,
      what = .MxHelperRun,
      seed = seed,
      grad_tol = control$grad_tol,
      nd_tol = control$nd_tol,
      ok_codes = control$ok_codes,
      require_finite_fit = control$require_finite_fit,
      hess_tol_abs = control$hess_tol_abs,
      hess_tol_rel = control$hess_tol_rel,
      check_condition = control$check_condition,
      cond_max = control$cond_max,
      silent = silent,
      force = TRUE,
      extraTries = tries
    )
  }
  done <- FALSE
  if (!is.null(x = peer)) {
    free <- names(x = OpenMx::omxGetParameters(model = fit))
    use <- intersect(x = names(x = peer), y = free)
    m <- tryCatch(
      expr = Try(
        m = OpenMx::omxSetParameters(
          model = fit,
          labels = use,
          values = peer[use]
        )
      ),
      error = function(e) {
        NULL
      }
    )
    if (inherits(x = m, what = "MxModel") && !NeedsRescue(m = m)) {
      fit <- m
      x$step <- "peer"
      done <- TRUE
    }
  }
  if (!done) {
    current <- OpenMx::mxOption(key = "Default optimizer")
    other <- setdiff(x = c("SLSQP", "CSOLNP"), y = current)[1]
    on.exit(
      expr = OpenMx::mxOption(
        key = "Default optimizer",
        value = current
      ),
      add = TRUE
    )
    OpenMx::mxOption(
      key = "Default optimizer",
      value = other
    )
    m <- Try(m = fit)
    if (inherits(x = m, what = "MxModel") && !NeedsRescue(m = m)) {
      fit <- m
      x$step <- "optimizer"
      done <- TRUE
    }
  }
  if (done) {
    x$fit <- fit
    x$converged <- TRUE
    good_fit <- .MxHelperIsGoodFit(
      x = fit,
      grad_tol = control$grad_tol,
      nd_tol = control$nd_tol,
      ok_codes = control$ok_codes,
      require_finite_fit = control$require_finite_fit
    )
    criterion <- attr(x = good_fit, which = "criterion")
    if (is.character(x = criterion)) {
      x$criterion <- criterion
    }
  }
  x$seconds <- x$seconds + proc.time()[["elapsed"]] - time0
  x
}
