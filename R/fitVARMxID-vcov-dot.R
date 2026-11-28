.FitVARMxIDVCov <- function(model,
                            sandwich,
                            robust,
                            idx,
                            parnames) {
  # sampling covariance matrix of the selected parameters for one id;
  # an NA matrix if the robust covariance matrix is not available
  if (isTRUE(robust)) {
    if (is.null(sandwich)) {
      sandwich <- .RobustSE(
        model = model
      )
    }
    if (is.null(sandwich) || is.null(sandwich$cov)) {
      out <- matrix(
        data = NA_real_,
        nrow = length(idx),
        ncol = length(idx)
      )
      colnames(out) <- rownames(out) <- parnames[idx]
      # nolint start
      return(out)
      # nolint end
    }
    model@output$vcov <- sandwich$cov
    model@output$standardErrors <- sandwich$SE
  }
  out <- OpenMx::mxSE(
    x = "parameter_vec",
    model = model,
    details = TRUE,
    silent = TRUE
  )$Cov
  out <- out[idx, idx, drop = FALSE]
  colnames(out) <- rownames(out) <- parnames[idx]
  out
}
