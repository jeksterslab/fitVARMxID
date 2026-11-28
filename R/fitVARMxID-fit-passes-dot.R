.FitVARMxIDFitPasses <- function(model,
                                 seed,
                                 robust,
                                 start,
                                 tries_explore,
                                 tries_local,
                                 max_attempts,
                                 silent,
                                 allowed_bounds,
                                 control) {
  # one id's whole pipeline in one worker,
  # then the robust covariance matrix;
  # each pass sets the seed (see .FitVARMxIDCall).
  # start = "data": mxRun() from the data-based starts,
  # a short local mxTryHard(), rescue 1, rescue 2.
  # start = "default": mxTryHard(), rescue 1, rescue 2.
  # Each pass runs only if the fit still needs rescue;
  # step names the pass that ended the fit.
  time0 <- proc.time()[["elapsed"]]
  needs_rescue <- function(x) {
    .MxHelperNeedsRescue(
      model = x,
      grad_tol = control$grad_tol,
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
  rescue <- function(x,
                     relax_on_last) {
    .FitVARMxIDCall(
      x = x,
      what = .MxHelperEnsureGoodHessian,
      seed = seed,
      tries_explore = tries_explore,
      tries_local = tries_local,
      max_attempts = max_attempts,
      grad_tol = control$grad_tol,
      hess_tol_abs = control$hess_tol_abs,
      hess_tol_rel = control$hess_tol_rel,
      check_condition = control$check_condition,
      cond_max = control$cond_max,
      abs_bnd_tol = control$abs_bnd_tol,
      rel_bnd_tol = control$rel_bnd_tol,
      allowed_bounds = allowed_bounds,
      factor = control$factor,
      relax_on_last = relax_on_last,
      relax_exclude = control$relax_exclude,
      protect_lb_zero = control$protect_lb_zero,
      ok_codes = control$ok_codes,
      require_finite_fit = control$require_finite_fit,
      rerun_code6 = control$rerun_code6,
      relax_streak = control$relax_streak,
      relax_min_attempt = control$relax_min_attempt,
      silent = silent
    )
  }
  tryhard <- function(x,
                      ...) {
    .FitVARMxIDCall(
      x = x,
      what = .MxHelperRun,
      seed = seed,
      grad_tol = control$grad_tol,
      ok_codes = control$ok_codes,
      require_finite_fit = control$require_finite_fit,
      hess_tol_abs = control$hess_tol_abs,
      hess_tol_rel = control$hess_tol_rel,
      check_condition = control$check_condition,
      cond_max = control$cond_max,
      silent = silent,
      ...
    )
  }
  if (identical(start, "data")) {
    step <- "run"
    fit <- .FitVARMxIDCall(
      x = model,
      what = function(x) {
        .MxHelperQuiet(
          expr = OpenMx::mxRun(
            model = x,
            silent = TRUE,
            suppressWarnings = TRUE
          ),
          silent = TRUE
        )
      },
      seed = seed
    )
    if (needs_rescue(fit)) {
      step <- "tryhard"
      fit <- tryhard(
        x = fit,
        extraTries = control$tries_start,
        jitterDistrib = "rnorm",
        scale = control$scale_start
      )
    }
  } else {
    step <- "tryhard"
    fit <- tryhard(
      x = model
    )
  }
  if (needs_rescue(fit)) {
    step <- "rescue1"
    fit <- rescue(
      x = fit,
      relax_on_last = control$relax_on_last
    )
  }
  if (needs_rescue(fit)) {
    step <- "rescue2"
    fit <- rescue(
      x = fit,
      relax_on_last = TRUE
    )
  }
  converged <- inherits(fit, "MxModel") && !needs_rescue(fit)
  if (isTRUE(robust)) {
    sandwich <- .RobustSE(
      model = fit
    )
  } else {
    sandwich <- NULL
  }
  list(
    fit = fit,
    converged = converged,
    sandwich = sandwich,
    step = step,
    seconds = proc.time()[["elapsed"]] - time0
  )
}
