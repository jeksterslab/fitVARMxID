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
                        mu0_fixed,
                        mu0_func,
                        mu0_free,
                        mu0_values,
                        mu0_lbound,
                        mu0_ubound,
                        sigma0_fixed,
                        sigma0_func,
                        sigma0_diag,
                        sigma0_d_free,
                        sigma0_d_values,
                        sigma0_d_lbound,
                        sigma0_d_ubound,
                        sigma0_d_equal,
                        sigma0_l_free,
                        sigma0_l_values,
                        sigma0_l_lbound,
                        sigma0_l_ubound,
                        robust,
                        method,
                        start,
                        seed,
                        tries_explore,
                        tries_local,
                        max_attempts,
                        silent,
                        ncores) {
  ncores <- .FitVARMxIDNCores(
    ncores = ncores,
    n = length(unique(data[[id]]))
  )

  if (!is.null(seed)) {
    # each id sets the seed before each of its passes;
    # restore the caller's random number stream on exit
    seed_old <- get0(
      x = ".Random.seed",
      envir = globalenv(),
      inherits = FALSE
    )
    on.exit(
      .FitVARMxIDSeedReset(
        seed_old = seed_old
      ),
      add = TRUE
    )
  }

  if (identical(method, "ols")) {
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
  if (identical(start, "data")) {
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
    mu0_fixed = mu0_fixed,
    mu0_func = mu0_func,
    mu0_free = mu0_free,
    mu0_values = mu0_values,
    mu0_lbound = mu0_lbound,
    mu0_ubound = mu0_ubound,
    sigma0_fixed = sigma0_fixed,
    sigma0_func = sigma0_func,
    sigma0_diag = sigma0_diag,
    sigma0_d_free = sigma0_d_free,
    sigma0_d_values = sigma0_d_values,
    sigma0_d_lbound = sigma0_d_lbound,
    sigma0_d_ubound = sigma0_d_ubound,
    sigma0_d_equal = sigma0_d_equal,
    sigma0_l_free = sigma0_l_free,
    sigma0_l_values = sigma0_l_values,
    sigma0_l_lbound = sigma0_l_lbound,
    sigma0_l_ubound = sigma0_l_ubound
  )

  if (identical(method, "ols")) {
    # nolint start
    return(
      .FitVARMxIDOLSAll(
        model = model,
        observed = observed,
        center = center,
        psi_diag = psi_diag,
        robust = robust,
        ncores = ncores
      )
    )
    # nolint end
  }

  # Softplus diagonal parameters underlying directly
  # estimated covariance matrices.
  #
  # Their lower bounds are admissible boundary solutions
  # corresponding to effectively zero variance components.
  free_parameters <- OpenMx::omxGetParameters(
    model[[1L]]
  )

  covariance_d_labels <- grep(
    pattern = "^(psi_d|theta_d|sigma0_d)(_|$)",
    x = names(free_parameters),
    value = TRUE
  )

  allowed_bounds <- list(
    lower = covariance_d_labels,
    upper = character(0)
  )

  if (isFALSE(silent) && interactive()) {
    # nocov start
    cat("\nModel fitting...\n")
    # nocov end
  }

  # each id's whole pipeline in one worker
  passes <- .FitVARMxIDApply(
    x = model,
    fun = .FitVARMxIDFitPasses,
    ncores = ncores,
    seed = seed,
    robust = robust,
    start = start,
    tries_explore = tries_explore,
    tries_local = tries_local,
    max_attempts = max_attempts,
    silent = silent,
    allowed_bounds = allowed_bounds,
    control = .FitVARMxIDControl()
  )

  # a worker that failed outside the passes keeps the id's model
  fit <- mapply(
    FUN = function(x, m) {
      if (is.list(x) && inherits(x$fit, "MxModel")) {
        x$fit
      } else {
        m
      }
    },
    x = passes,
    m = model,
    SIMPLIFY = FALSE
  )
  converged <- vapply(
    X = passes,
    FUN = function(x) {
      is.list(x) && isTRUE(x$converged)
    },
    FUN.VALUE = logical(1)
  )
  # the pass that ended each id's fit, the test that accepted it,
  # whether it ended at a boundary solution, and its time in seconds
  fitting <- data.frame(
    id = names(model),
    step = vapply(
      X = passes,
      FUN = function(x) {
        if (is.list(x) && is.character(x$step)) {
          x$step
        } else {
          NA_character_
        }
      },
      FUN.VALUE = character(1)
    ),
    criterion = vapply(
      X = passes,
      FUN = function(x) {
        if (is.list(x) && is.character(x$criterion)) {
          x$criterion
        } else {
          NA_character_
        }
      },
      FUN.VALUE = character(1)
    ),
    boundary = vapply(
      X = passes,
      FUN = function(x) {
        is.list(x) && isTRUE(x$boundary)
      },
      FUN.VALUE = logical(1)
    ),
    seconds = vapply(
      X = passes,
      FUN = function(x) {
        if (is.list(x) && is.numeric(x$seconds)) {
          x$seconds
        } else {
          NA_real_
        }
      },
      FUN.VALUE = numeric(1)
    ),
    stringsAsFactors = FALSE
  )
  rownames(fitting) <- NULL
  if (robust) {
    sandwich <- lapply(
      X = passes,
      FUN = function(x) {
        if (is.list(x)) {
          x$sandwich
        } else {
          NULL
        }
      }
    )
  } else {
    sandwich <- NULL
  }

  model_names <- names(model)
  names(fit) <- model_names
  names(converged) <- model_names
  if (!is.null(sandwich)) {
    names(sandwich) <- model_names
  }

  list(
    model = model,
    fit = fit,
    converged = converged,
    robust = sandwich,
    fitting = fitting
  )
}
