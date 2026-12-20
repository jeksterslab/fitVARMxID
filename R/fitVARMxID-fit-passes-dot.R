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
  # Then one restart if the fit ended in a corner (.FitVARMxIDCorner()).
  # Each pass runs only if the fit still needs rescue;
  # step names the pass that ended the fit,
  # criterion the test that accepted it,
  # boundary whether it ended at a boundary solution.
  time0 <- proc.time()[["elapsed"]]
  needs_rescue <- function(x) {
    .MxHelperNeedsRescue(
      model = x,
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
      nd_tol = control$nd_tol,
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
      nd_tol = control$nd_tol,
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
  run <- function(x) {
    # mxRun(), then a short local mxTryHard() if needed
    step <- "run"
    fit <- .FitVARMxIDCall(
      x = x,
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
    list(
      fit = fit,
      step = step
    )
  }
  if (identical(x = start, y = "data")) {
    fit <- run(x = model)
    step <- fit$step
    fit <- fit$fit
  } else {
    step <- "tryhard"
    fit <- tryhard(
      x = model
    )
  }
  boundary <- function(x) {
    .FitVARMxIDBoundary(
      x = x,
      control = control,
      allowed_bounds = allowed_bounds
    )
  }
  # a boundary solution skips the rescue passes:
  # more tries cannot move it
  at_boundary <- needs_rescue(fit) && boundary(fit)
  if (!at_boundary && needs_rescue(fit)) {
    step <- "rescue1"
    fit <- rescue(
      x = fit,
      relax_on_last = control$relax_on_last
    )
  }
  if (!at_boundary && needs_rescue(fit)) {
    step <- "rescue2"
    fit <- rescue(
      x = fit,
      relax_on_last = TRUE
    )
  }
  # a fit in a corner of the LDL parameterization runs once more from
  # outside it; the new fit is kept only if it is better and converged
  corner <- tryCatch(
    expr = .FitVARMxIDCorner(
      fit = fit,
      observed = fit$expectation$dims
    ),
    error = function(e) {
      NULL
    }
  )
  if (!is.null(x = corner)) {
    corner <- run(x = corner)$fit
    better <- isTRUE(x = corner$output$fit < fit$output$fit - 1e-6)
    if (better && !needs_rescue(corner)) {
      step <- "restart"
      fit <- corner
    }
  }
  converged <- inherits(x = fit, what = "MxModel") && !needs_rescue(fit)
  at_boundary <- !converged && boundary(fit)
  # the test that accepted the fit: "gradient" or "newton"
  criterion <- NA_character_
  if (converged) {
    good_fit <- .MxHelperIsGoodFit(
      x = fit,
      grad_tol = control$grad_tol,
      nd_tol = control$nd_tol,
      ok_codes = control$ok_codes,
      require_finite_fit = control$require_finite_fit
    )
    if (is.character(x = attr(x = good_fit, which = "criterion"))) {
      criterion <- attr(x = good_fit, which = "criterion")
    }
  }
  if (isTRUE(x = robust)) {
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
    criterion = criterion,
    boundary = at_boundary,
    seconds = proc.time()[["elapsed"]] - time0
  )
}
