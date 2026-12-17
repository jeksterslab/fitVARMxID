.FitVARMxIDHessianStep <- function(value = 1e-5) {
  # the step size of the numerical Hessian of OpenMx;
  # returns the value in use before, to restore it.
  # The default of OpenMx (1e-7) gave standard errors up to 3% off
  # with measurement error; this one, less than 0.03%
  # (spec 2026-12-16-release-1-1-1, part B).
  # OpenMx reads the step size from the global options only.
  # "Gradient iterations" stays as it is: the optimizer uses it too,
  # and 2 iterations cost 5 to 13% more likelihood evaluations.
  old <- OpenMx::mxOption(key = "Gradient step size")
  OpenMx::mxOption(
    key = "Gradient step size",
    value = value
  )
  invisible(x = old)
}
