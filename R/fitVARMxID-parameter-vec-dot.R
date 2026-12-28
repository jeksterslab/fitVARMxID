.FitVARMxParameterVec <- function(mean_str,
                                  beta,
                                  nu,
                                  psi,
                                  theta,
                                  mu0,
                                  sigma0,
                                  scale = NULL) {
  if (is.null(x = mu0[["mu0_vec"]])) {
    mu0_vec <- NA
    mu0_vec_labels <- NA
  } else {
    mu0_vec <- "mu0_vec"
    mu0_vec_labels <- c(
      mu0$mu0_vec$labels
    )
  }
  if (is.null(x = sigma0[["sigma0_vec"]])) {
    sigma0_vec <- NA
    sigma0_vec_labels <- NA
  } else {
    sigma0_vec <- "sigma0_vec"
    sigma0_vec_labels <- c(
      sigma0$sigma0_vec$labels
    )
  }
  if (is.null(x = mean_str[["mu_vec"]])) {
    mu_vec <- NA
    mu_vec_labels <- NA
  } else {
    mu_vec <- "mu_vec"
    mu_vec_labels <- c(
      mean_str$mu_vec$labels
    )
  }
  if (is.null(x = mean_str[["alpha_vec"]])) {
    alpha_vec <- NA
    alpha_vec_labels <- NA
  } else {
    alpha_vec <- "alpha_vec"
    alpha_vec_labels <- c(
      mean_str$alpha_vec$labels
    )
  }
  if (is.null(x = beta[["beta_vec"]])) {
    beta_vec <- NA
    beta_vec_labels <- NA
  } else {
    beta_vec <- "beta_vec"
    # the row names: the labels of the free elements, or,
    # with `stable = TRUE`, the names of the algebra elements
    beta_vec_labels <- dimnames(
      x = beta$beta_vec
    )[[1]]
  }
  if (is.null(x = nu[["nu_vec"]])) {
    nu_vec <- NA
    nu_vec_labels <- NA
  } else {
    nu_vec <- "nu_vec"
    nu_vec_labels <- c(
      nu$nu_vec$labels
    )
  }
  if (is.null(x = psi[["psi_vec"]])) {
    psi_vec <- NA
    psi_vec_labels <- NA
  } else {
    psi_vec <- "psi_vec"
    psi_vec_labels <- c(
      psi$psi_vec$labels
    )
  }
  if (is.null(x = theta[["theta_vec"]])) {
    theta_vec <- NA
    theta_vec_labels <- NA
  } else {
    theta_vec <- "theta_vec"
    theta_vec_labels <- c(
      theta$theta_vec$labels
    )
  }
  parameter_vec <- c(
    mu_vec,
    alpha_vec,
    beta_vec,
    psi_vec,
    nu_vec,
    theta_vec,
    mu0_vec,
    sigma0_vec
  )
  parameter_vec <- parameter_vec[
    stats::complete.cases(
      parameter_vec
    )
  ]
  parameter_vec <- paste0(
    parameter_vec,
    collapse = ","
  )
  parameter_vec_labels <- c(
    mu_vec_labels,
    alpha_vec_labels,
    beta_vec_labels,
    psi_vec_labels,
    nu_vec_labels,
    theta_vec_labels,
    mu0_vec_labels,
    sigma0_vec_labels
  )
  parameter_vec_labels <- parameter_vec_labels[
    stats::complete.cases(
      parameter_vec_labels
    )
  ]
  scaled <- .FitVARMxIDScaleIsOn(
    scale = scale
  ) && length(x = parameter_vec_labels) > 0
  out <- list(
    parameter_vec = OpenMx::mxAlgebraFromString(
      algString = paste0(
        "rbind(",
        parameter_vec,
        ")",
        if (scaled) {
          " * parameter_scale"
        }
      ),
      name = "parameter_vec",
      dimnames = list(
        parameter_vec_labels,
        "parameter_vec"
      )
    )
  )
  if (scaled) {
    # from internal units to the units of the data
    out$parameter_scale <- OpenMx::mxMatrix(
      type = "Full",
      nrow = length(x = parameter_vec_labels),
      ncol = 1,
      free = FALSE,
      values = .FitVARMxIDScaleNames(
        parnames = parameter_vec_labels,
        scale = scale
      ),
      dimnames = list(
        parameter_vec_labels,
        "parameter_scale"
      ),
      name = "parameter_scale"
    )
  }
  out
}
