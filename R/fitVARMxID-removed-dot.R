.FitVARMxIDRemoved <- function() {
  # the arguments of FitVARMxID() removed in 1.1.0, with their replacements:
  # the per-matrix arguments (the internal arguments of .FitVARMxID()),
  # `robust`, and the fitting options
  pattern <- "^(mu0|sigma0|mu|alpha|beta|psi|nu|theta)_(.*)$"
  roles <- c(
    mu = "setpoint",
    alpha = "intercept",
    beta = "effects",
    psi = "noise",
    nu = "obs_intercept",
    theta = "error",
    mu0 = "init_mean",
    sigma0 = "init_cov"
  )
  structure <- c(
    psi_diag = "`noise`",
    theta_diag = "`error`",
    theta_fixed = "`error`",
    mu0_fixed = "`initial`",
    mu0_func = "`initial`",
    sigma0_fixed = "`initial`",
    sigma0_func = "`initial`"
  )
  tuning <- c(
    "seed",
    "tries_explore",
    "tries_local",
    "max_attempts",
    "silent",
    "ncores"
  )
  greek <- grep(
    pattern = pattern,
    x = names(x = formals(fun = .FitVARMxID)),
    value = TRUE
  )
  role <- roles[sub(pattern = pattern, replacement = "\\1", x = greek)]
  suffix <- sub(pattern = pattern, replacement = "\\2", x = greek)
  block <- rep(x = "free", times = length(x = greek))
  for (i in c("values", "lbound", "ubound", "equal")) {
    block[endsWith(x = suffix, suffix = i)] <- i
  }
  blocks <- paste0("`", block, "$", role, "`")
  names(x = blocks) <- greek
  blocks[names(x = structure)] <- structure
  options <- paste0("`control = FitVARMxIDControl(", tuning, ")`")
  names(x = options) <- tuning
  c(
    blocks,
    robust = "`se`",
    options
  )
}
