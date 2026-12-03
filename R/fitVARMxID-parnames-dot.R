.FitVARMxIDParnames <- function(object) {
  # names of the reported parameters (`parameter_vec`), shared by all ids;
  # from the first converged fit, else from the first model
  # (skipped ids have no model)
  fit <- object$output[object$converged]
  if (.FitVARMxIDIsOLS(object = object)) {
    if (length(x = fit) == 0) {
      fit <- Filter(f = Negate(f = is.null), x = object$output)
    }
    out <- names(x = fit[[1]]$coef)
  } else {
    model <- if (length(x = fit) > 0) {
      fit[[1]]
    } else {
      Filter(f = Negate(f = is.null), x = object$model)[[1]]
    }
    out <- rownames(
      x = OpenMx::mxEvalByName(
        name = "parameter_vec",
        model = model,
        compute = TRUE
      )
    )
  }
  out
}
