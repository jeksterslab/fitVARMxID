.FitVARMxIDVCov <- function(model,
                            idx,
                            parnames) {
  # model-based sampling covariance matrix
  # of the selected parameters for one id:
  # the delta method in closed form, or, when the derivatives have
  # none (`stable = TRUE`), the numerical ones of mxSE()
  par <- model$output$vcov
  jac <- if (is.null(x = colnames(x = par))) {
    NULL
  } else {
    .FitVARMxIDJacobian(
      model = model,
      parnames = parnames[idx],
      labels = colnames(x = par)
    )
  }
  if (is.null(x = jac)) {
    out <- OpenMx::mxSE(
      x = "parameter_vec",
      model = model,
      details = TRUE,
      silent = TRUE
    )$Cov
    out <- out[idx, idx, drop = FALSE]
  } else {
    factor <- .FitVARMxIDScaleModel(model = model)
    if (!is.null(x = factor)) {
      # rows: the reported parameters, in the units of the data
      jac <- jac * unname(obj = factor[parnames[idx]])
    }
    out <- jac %*% par %*% t(x = jac)
  }
  colnames(x = out) <- rownames(x = out) <- parnames[idx]
  out
}
