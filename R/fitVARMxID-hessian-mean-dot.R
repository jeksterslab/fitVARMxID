.FitVARMxIDHessianMean <- function(model) {
  # the block of the Hessian for the means (`center = TRUE`), computed
  # again with its own step (spec 2026-12-26-hessian-step, revision 3).
  # Close to instability, and in dense data, `effects` needs a small
  # step. A mean has a large standard error there, and -2LL changes too
  # little over a small step: rounding gave standard errors of the means
  # up to 3% off. Given the other parameters, -2LL is exactly quadratic
  # in the means, so a large step has no error of its own.
  # The other elements stay. The model is returned as it is when it has
  # no free mean or no usable Hessian, or when the new one is not
  # positive definite.
  Mean <- function() {
    hessian <- model@output$hessian
    means <- intersect(
      x = rownames(x = hessian),
      y = model@matrices$mu@labels[model@matrices$mu@free]
    )
    if (length(x = means) == 0L) {
      out <- model
    } else {
      # OpenMx moves a parameter by up to 1000 times the step:
      # about one standard error given the other parameters
      curvature <- diag(x = hessian)[means]
      step <- sqrt(x = 2 / max(curvature)) / 1000
      others <- setdiff(
        x = names(x = OpenMx::omxGetParameters(model = model)),
        y = means
      )
      part <- model
      if (length(x = others) > 0L) {
        part <- OpenMx::omxSetParameters(
          model = part,
          labels = others,
          free = FALSE
        )
      }
      part <- OpenMx::mxModel(
        model = part,
        OpenMx::mxComputeSequence(
          steps = list(
            OpenMx::mxComputeNumericDeriv(
              stepSize = step,
              iterations = 2L,
              checkGradient = FALSE
            ),
            OpenMx::mxComputeReportDeriv()
          )
        )
      )
      part <- .MxHelperQuiet(
        expr = OpenMx::mxRun(
          model = part,
          silent = TRUE,
          suppressWarnings = TRUE
        ),
        silent = TRUE
      )
      hessian[means, means] <- part@output$hessian[means, means]
      # an error here (not positive definite) leaves the model as it is
      vcov <- 2 * chol2inv(x = chol(x = hessian))
      dimnames(x = vcov) <- dimnames(x = hessian)
      out <- model
      out@output$hessian <- hessian
      out@output$vcov <- vcov
      out@output$standardErrors[] <- sqrt(x = diag(x = vcov))
    }
    out
  }
  tryCatch(
    expr = Mean(),
    error = function(e) {
      model
    }
  )
}
