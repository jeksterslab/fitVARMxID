.FitVARMxIDDiagnostics <- function(fit,
                                   ct,
                                   control,
                                   scale = NULL) {
  # the diagnostics of one id from its fit (no extra OpenMx run):
  # an MxModel (method = "ml"), the list of .FitVARMxIDOLS()
  # (method = "ols"), or NULL (not fitted);
  # `scale`: the internal units of the fit. The -2LL and the smallest
  # eigenvalues are converted to the units of the data; the gradient,
  # the Hessian, and the bounds stay in internal units
  scaled <- .FitVARMxIDScaleIsOn(
    scale = scale
  )
  out <- list(
    status_code = NA_integer_,
    minus2ll = NA_real_,
    max_abs_grad = NA_real_,
    hessian_pd = NA,
    vcov_eigen_ratio = NA_real_,
    admissible = FALSE,
    at_bounds = NA_character_,
    var_at_bound = NA_character_,
    var_near_zero = NA_character_,
    psi_eigen_min = NA_real_,
    theta_eigen_min = NA_real_,
    stationary = NA
  )
  Ratio <- function(x) {
    # smallest over largest eigenvalue of a symmetric matrix
    ratio <- NA_real_
    if (is.matrix(x = x) && length(x = x) > 0 && all(is.finite(x = x))) {
      eig <- eigen(
        x = 0.5 * (x + t(x = x)),
        symmetric = TRUE,
        only.values = TRUE
      )$values
      ratio <- min(eig) / max(eig)
    }
    ratio
  }
  Stationary <- function(beta) {
    stationary <- NA
    if (
      is.matrix(x = beta) && length(x = beta) > 0 &&
        all(is.finite(x = beta))
    ) {
      eig <- eigen(
        x = beta,
        only.values = TRUE
      )$values
      stationary <- if (isTRUE(x = ct)) {
        max(Re(z = eig)) < 0
      } else {
        max(Mod(z = eig)) < 1
      }
    }
    stationary
  }
  Labels <- function(x) {
    if (length(x = x) == 0) {
      NA_character_
    } else {
      paste0(x, collapse = ", ")
    }
  }
  Get <- function(name) {
    # the value of a matrix or the stored result of an algebra
    # of the fitted model (no evaluation)
    x <- tryCatch(
      expr = fit[[name]],
      error = function(e) {
        NULL
      }
    )
    if (inherits(x = x, what = "MxAlgebra")) {
      x <- x$result
    } else if (inherits(x = x, what = "MxMatrix")) {
      x <- x$values
    } else {
      x <- NULL
    }
    x
  }
  if (inherits(x = fit, what = "MxModel")) {
    output <- fit$output
    pars <- OpenMx::omxGetParameters(model = fit)
    if (!is.null(x = output$status$code)) {
      out$status_code <- as.integer(x = output$status$code)
    }
    if (is.numeric(x = output$minimum)) {
      out$minus2ll <- output$minimum
      if (scaled) {
        # the density of y = s * y* is that of y* over s,
        # once for each value that is not missing
        n <- colSums(
          x = !is.na(
            x = fit$data$observed[, names(x = scale$observed), drop = FALSE]
          )
        )
        out$minus2ll <- out$minus2ll +
          2 * sum(n * log(x = scale$observed))
      }
    }
    if (length(x = output$gradient) > 0) {
      out$max_abs_grad <- max(abs(x = output$gradient))
    }
    out$hessian_pd <- .MxHelperHasPdHessian(
      x = fit,
      hess_tol_abs = control$hess_tol_abs,
      hess_tol_rel = control$hess_tol_rel
    )
    hessian <- output$hessian
    out$vcov_eigen_ratio <- Ratio(x = hessian)
    if (isTRUE(x = out$hessian_pd)) {
      se2 <- tryCatch(
        expr = diag(x = solve(a = hessian)),
        error = function(e) {
          NA_real_
        }
      )
      out$admissible <- all(is.finite(x = pars)) &&
        all(is.finite(x = se2)) && all(se2 > 0)
    }
    bounds <- tryCatch(
      expr = .MxHelperAtBounds(
        x = fit,
        abs_bnd_tol = control$abs_bnd_tol,
        rel_bnd_tol = control$rel_bnd_tol
      ),
      error = function(e) {
        NULL
      }
    )
    if (!is.null(x = bounds)) {
      at <- names(x = pars)[
        which(x = (bounds$at_lb | bounds$at_ub) %in% TRUE)
      ]
      out$at_bounds <- Labels(x = at)
      out$var_at_bound <- Labels(
        x = grep(
          pattern = "^(psi_d|theta_d)(_|$)",
          x = at,
          value = TRUE
        )
      )
    }
    # the variances of the observed variables, for flags that do not
    # depend on the units (1 without data)
    Scale <- function(k) {
      scale <- rep(x = 1, times = k)
      observed <- tryCatch(
        expr = fit$data$observed,
        error = function(e) {
          NULL
        }
      )
      dims <- tryCatch(
        expr = fit$expectation$dims,
        error = function(e) {
          NULL
        }
      )
      if (
        is.data.frame(x = observed) && length(x = dims) == k &&
          all(dims %in% names(x = observed))
      ) {
        scale <- vapply(
          X = dims,
          FUN = function(j) {
            stats::var(x = observed[[j]], na.rm = TRUE)
          },
          FUN.VALUE = numeric(length = 1),
          USE.NAMES = FALSE
        )
        scale[!is.finite(x = scale) | scale <= 0] <- 1
      }
      scale
    }
    near <- character(length = 0)
    for (block in c("psi", "theta")) {
      free <- any(startsWith(x = names(x = pars), prefix = paste0(block, "_")))
      if (free) {
        x <- Get(name = block)
        if (
          is.matrix(x = x) && length(x = x) > 0 && all(is.finite(x = x))
        ) {
          x <- 0.5 * (x + t(x = x))
          eig <- eigen(
            x = if (scaled) {
              x * .FitVARMxIDScaleFactor(name = block, scale = scale)
            } else {
              x
            },
            symmetric = TRUE,
            only.values = TRUE
          )$values
          out[[paste0(block, "_eigen_min")]] <- min(eig)
          # a variance near zero relative to the variance of its variable
          # (the estimates of a variance of zero stop near 2e-6 in
          # the units of the data, not at zero)
          small <- which(x = diag(x = x) <= 1e-4 * Scale(k = nrow(x = x)))
          # near singular: the smallest eigenvalue of the correlation
          # matrix (correlations of about -1 or 1)
          singular <- FALSE
          if (length(x = small) == 0 && nrow(x = x) > 1L) {
            r <- stats::cov2cor(V = x)
            singular <- min(
              eigen(x = r, symmetric = TRUE, only.values = TRUE)$values
            ) <= 1e-4
          }
          near <- c(
            near,
            if (length(x = small) > 0) {
              paste0(block, "[", small, ",", small, "]")
            },
            if (singular) {
              paste0(block, " (near singular)")
            }
          )
        }
      }
    }
    out$var_near_zero <- Labels(x = near)
    beta <- Get(name = "beta")
    out$stationary <- Stationary(beta = beta)
  } else if (is.list(x = fit) && !is.null(x = fit$coef)) {
    out$minus2ll <- fit$m2ll
    out$vcov_eigen_ratio <- Ratio(x = fit$vcov)
    out$stationary <- fit$stable
    if (is.matrix(x = fit$vcov)) {
      se2 <- diag(x = fit$vcov)
      out$admissible <- all(is.finite(x = fit$coef)) &&
        all(is.finite(x = se2)) && all(se2 > 0)
    }
  }
  out
}
