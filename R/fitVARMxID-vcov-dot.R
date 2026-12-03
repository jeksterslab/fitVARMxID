.FitVARMxIDVCov <- function(model,
                            idx,
                            parnames) {
  # model-based sampling covariance matrix
  # of the selected parameters for one id
  out <- OpenMx::mxSE(
    x = "parameter_vec",
    model = model,
    details = TRUE,
    silent = TRUE
  )$Cov
  out <- out[idx, idx, drop = FALSE]
  colnames(x = out) <- rownames(x = out) <- parnames[idx]
  out
}
