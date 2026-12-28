.FitVARMxIDCall <- function(x,
                            what,
                            seed,
                            ...) {
  # one fitting pass for one id:
  # the same seed for every id and pass,
  # so the result does not depend on ncores or on the other ids;
  # NULL when the pass fails: the output of its input model may not be
  # about its values, so the caller says which model stays.
  # The step of the numerical Hessian is that of the id: first from the
  # starting values; when the estimates ask for another one (by more
  # than a factor of 2), the model runs once more from its solution.
  # The means take a step of their own (.FitVARMxIDHessianMean()).
  # .FitVARMxIDApply() restores the user's step.
  Run <- function(expr) {
    tryCatch(
      expr = expr,
      error = function(e) {
        NULL
      }
    )
  }
  model <- inherits(x = x, what = "MxModel")
  if (model) {
    step <- .FitVARMxIDHessianRule(model = x)
    .FitVARMxIDHessianStep(value = step)
  }
  if (!is.null(x = seed)) {
    set.seed(seed = seed)
  }
  out <- Run(expr = what(x, ...))
  if (model && inherits(x = out, what = "MxModel")) {
    new <- .FitVARMxIDHessianRule(model = out)
    if (abs(x = log2(x = new / step)) > 1) {
      .FitVARMxIDHessianStep(value = new)
      again <- Run(
        expr = .MxHelperQuiet(
          expr = OpenMx::mxRun(
            model = out,
            silent = TRUE,
            suppressWarnings = TRUE
          ),
          silent = TRUE
        )
      )
      # the same solution, with the new Hessian
      if (
        inherits(x = again, what = "MxModel") &&
          isTRUE(x = again$output$fit <= out$output$fit + 1e-4)
      ) {
        out <- again
        step <- new
      }
    }
    if (step < 1e-5) {
      # smaller than the largest step: too small for the means
      out <- .FitVARMxIDHessianMean(model = out)
    }
  }
  if (inherits(x = out, what = "MxModel")) {
    out
  } else {
    NULL
  }
}
