.FitVARMxID <- function(data,
                        observed,
                        id,
                        time,
                        ct,
                        center,
                        mu_fixed,
                        mu_free,
                        mu_values,
                        mu_lbound,
                        mu_ubound,
                        alpha_fixed,
                        alpha_free,
                        alpha_values,
                        alpha_lbound,
                        alpha_ubound,
                        beta_fixed,
                        beta_free,
                        beta_values,
                        beta_lbound,
                        beta_ubound,
                        psi_diag,
                        psi_fixed,
                        psi_d_free,
                        psi_d_values,
                        psi_d_lbound,
                        psi_d_ubound,
                        psi_d_equal,
                        psi_l_free,
                        psi_l_values,
                        psi_l_lbound,
                        psi_l_ubound,
                        nu_fixed,
                        nu_free,
                        nu_values,
                        nu_lbound,
                        nu_ubound,
                        theta_diag,
                        theta_fixed,
                        theta_d_free,
                        theta_d_values,
                        theta_d_lbound,
                        theta_d_ubound,
                        theta_d_equal,
                        theta_l_free,
                        theta_l_values,
                        theta_l_lbound,
                        theta_l_ubound,
                        mu0_func,
                        mu0_values,
                        sigma0_func,
                        sigma0_d_values,
                        sigma0_l_values,
                        robust,
                        method,
                        start,
                        seed,
                        tries_explore,
                        tries_local,
                        max_attempts,
                        rescue,
                        stable,
                        silent,
                        ncores,
                        scale) {
  # data checks once per call: skipped ids are not built or fitted
  checks <- .CheckFitVARMxIDData(
    data = data,
    observed = observed,
    id = id,
    time = time,
    ct = ct
  )
  keep <- is.na(x = checks$message)
  if (!all(keep)) {
    # per-id lists of values follow the kept ids
    Keep <- function(x) {
      .FitVARMxIDPerID(
        args = list(x_values = x),
        keep = keep,
        n = length(x = keep)
      )$x_values
    }
    data <- data[data[[id]] %in% checks$id[keep], , drop = FALSE]
    mu_values <- Keep(x = mu_values)
    alpha_values <- Keep(x = alpha_values)
    beta_values <- Keep(x = beta_values)
    psi_d_values <- Keep(x = psi_d_values)
    psi_l_values <- Keep(x = psi_l_values)
    nu_values <- Keep(x = nu_values)
    theta_d_values <- Keep(x = theta_d_values)
    theta_l_values <- Keep(x = theta_l_values)
    mu0_values <- Keep(x = mu0_values)
    sigma0_d_values <- Keep(x = sigma0_d_values)
    sigma0_l_values <- Keep(x = sigma0_l_values)
    # bounds in the units of each id (see .FitVARMxIDBlocks())
    mu_lbound <- Keep(x = mu_lbound)
    mu_ubound <- Keep(x = mu_ubound)
    alpha_lbound <- Keep(x = alpha_lbound)
    alpha_ubound <- Keep(x = alpha_ubound)
    beta_lbound <- Keep(x = beta_lbound)
    beta_ubound <- Keep(x = beta_ubound)
    psi_d_lbound <- Keep(x = psi_d_lbound)
    psi_d_ubound <- Keep(x = psi_d_ubound)
    nu_lbound <- Keep(x = nu_lbound)
    nu_ubound <- Keep(x = nu_ubound)
    theta_d_lbound <- Keep(x = theta_d_lbound)
    theta_d_ubound <- Keep(x = theta_d_ubound)
  }
  ncores <- .FitVARMxIDNCores(
    ncores = ncores,
    n = max(1L, sum(keep))
  )
  # the data in the internal units of each id: every step below works
  # in them, as do the values and bounds (see .FitVARMxIDBlocks());
  # `parameter_vec` and the diagnostics are in the units of the data
  if (.FitVARMxIDScaleIsOn(scale = scale)) {
    at <- match(
      x = as.character(x = data[[id]]),
      table = rownames(x = scale$observed)
    )
    for (j in observed) {
      data[[j]] <- data[[j]] / unname(obj = scale$observed[at, j])
    }
    if (isTRUE(x = ct)) {
      data[[time]] <- data[[time]] / unname(obj = scale$time[at])
    }
  }

  if (!is.null(x = seed)) {
    # each id sets the seed before each of its passes;
    # restore the caller's random number stream on exit
    seed_old <- get0(
      x = ".Random.seed",
      envir = globalenv(),
      inherits = FALSE
    )
    on.exit(
      expr = .FitVARMxIDSeedReset(
        seed_old = seed_old
      ),
      add = TRUE
    )
  }

  if (identical(x = method, y = "ols")) {
    .FitVARMxIDCheckOLS(
      ct = ct,
      center = center,
      mu_fixed = mu_fixed,
      mu_free = mu_free,
      alpha_fixed = alpha_fixed,
      alpha_free = alpha_free,
      psi_fixed = psi_fixed,
      psi_d_free = psi_d_free,
      psi_d_equal = psi_d_equal,
      psi_l_free = psi_l_free,
      nu_fixed = nu_fixed,
      theta_fixed = theta_fixed,
      theta_d_values = theta_d_values
    )
    # starting values are not used
    start <- "default"
  }
  model <- list()
  out <- NULL
  if (any(keep)) {
    if (identical(x = start, y = "data")) {
      # data-based starts per id for free blocks without user values
      starts <- .FitVARMxIDStarts(
        data = data,
        observed = observed,
        id = id,
        time = time,
        ct = ct,
        center = center,
        mu_fixed = mu_fixed,
        mu_free = mu_free,
        mu_values = mu_values,
        mu_lbound = mu_lbound,
        mu_ubound = mu_ubound,
        alpha_fixed = alpha_fixed,
        alpha_free = alpha_free,
        alpha_values = alpha_values,
        alpha_lbound = alpha_lbound,
        alpha_ubound = alpha_ubound,
        beta_fixed = beta_fixed,
        beta_free = beta_free,
        beta_values = beta_values,
        beta_lbound = beta_lbound,
        beta_ubound = beta_ubound,
        psi_diag = psi_diag,
        psi_fixed = psi_fixed,
        psi_d_free = psi_d_free,
        psi_d_values = psi_d_values,
        psi_d_lbound = psi_d_lbound,
        psi_d_ubound = psi_d_ubound,
        psi_d_equal = psi_d_equal,
        psi_l_free = psi_l_free,
        psi_l_values = psi_l_values,
        theta_fixed = theta_fixed,
        theta_d_free = theta_d_free,
        theta_d_values = theta_d_values,
        theta_d_lbound = theta_d_lbound,
        theta_d_ubound = theta_d_ubound,
        theta_d_equal = theta_d_equal
      )
      mu_values <- starts$mu_values
      alpha_values <- starts$alpha_values
      beta_values <- starts$beta_values
      psi_d_values <- starts$psi_d_values
      psi_l_values <- starts$psi_l_values
      theta_d_values <- starts$theta_d_values
    }

    model <- .FitVARMxIDBuildModelID(
      data = data,
      observed = observed,
      id = id,
      time = time,
      ct = ct,
      center = center,
      mu_fixed = mu_fixed,
      mu_free = mu_free,
      mu_values = mu_values,
      mu_lbound = mu_lbound,
      mu_ubound = mu_ubound,
      alpha_fixed = alpha_fixed,
      alpha_free = alpha_free,
      alpha_values = alpha_values,
      alpha_lbound = alpha_lbound,
      alpha_ubound = alpha_ubound,
      beta_fixed = beta_fixed,
      beta_free = beta_free,
      beta_values = beta_values,
      beta_lbound = beta_lbound,
      beta_ubound = beta_ubound,
      psi_diag = psi_diag,
      psi_fixed = psi_fixed,
      psi_d_free = psi_d_free,
      psi_d_values = psi_d_values,
      psi_d_lbound = psi_d_lbound,
      psi_d_ubound = psi_d_ubound,
      psi_d_equal = psi_d_equal,
      psi_l_free = psi_l_free,
      psi_l_values = psi_l_values,
      psi_l_lbound = psi_l_lbound,
      psi_l_ubound = psi_l_ubound,
      nu_fixed = nu_fixed,
      nu_free = nu_free,
      nu_values = nu_values,
      nu_lbound = nu_lbound,
      nu_ubound = nu_ubound,
      theta_diag = theta_diag,
      theta_fixed = theta_fixed,
      theta_d_free = theta_d_free,
      theta_d_values = theta_d_values,
      theta_d_lbound = theta_d_lbound,
      theta_d_ubound = theta_d_ubound,
      theta_d_equal = theta_d_equal,
      theta_l_free = theta_l_free,
      theta_l_values = theta_l_values,
      theta_l_lbound = theta_l_lbound,
      theta_l_ubound = theta_l_ubound,
      mu0_func = mu0_func,
      mu0_values = mu0_values,
      sigma0_func = sigma0_func,
      sigma0_d_values = sigma0_d_values,
      sigma0_l_values = sigma0_l_values,
      stable = stable,
      method = method,
      scale = scale
    )
    built <- vapply(
      X = model,
      FUN = inherits,
      FUN.VALUE = logical(length = 1),
      what = "MxModel"
    )
    if (any(built)) {
      if (identical(x = method, y = "ols")) {
        out <- .FitVARMxIDOLSAll(
          model = model[built],
          observed = observed,
          center = center,
          psi_diag = psi_diag,
          robust = robust
        )
      } else {
        out <- .FitVARMxIDML(
          model = model[built],
          seed = seed,
          robust = robust,
          start = start,
          tries_explore = tries_explore,
          tries_local = tries_local,
          max_attempts = max_attempts,
          rescue = rescue,
          silent = silent,
          ncores = ncores,
          user_bounds = .FitVARMxIDUserBounds(
            model = model[built][[1L]],
            lbound = list(
              mu = mu_lbound,
              alpha = alpha_lbound,
              beta = beta_lbound,
              nu = nu_lbound,
              psi_d = psi_d_lbound,
              theta_d = theta_d_lbound
            ),
            ubound = list(
              mu = mu_ubound,
              alpha = alpha_ubound,
              beta = beta_ubound,
              nu = nu_ubound,
              psi_d = psi_d_ubound,
              theta_d = theta_d_ubound
            )
          )
        )
      }
    }
  }
  .FitVARMxIDExpand(
    out = out,
    model = model,
    checks = checks,
    k = length(x = observed),
    ct = ct,
    scale = scale
  )
}
