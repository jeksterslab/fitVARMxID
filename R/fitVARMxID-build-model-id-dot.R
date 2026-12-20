.FitVARMxIDBuildModelID <- function(data,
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
                                    stable = FALSE) {
  # serial: one model is built in full; the model of every other id is
  # a copy with its own name, data, and starting values
  rows <- .FitVARMxIDRows(
    data = data,
    id = id
  )
  ids <- sort(
    x = unique(x = data[[id]])
  )
  n <- length(x = ids)
  k <- length(x = observed)
  statenames <- paste0(
    "eta",
    seq_len(length.out = k)
  )
  values <- lapply(
    X = list(
      mu = mu_values,
      alpha = alpha_values,
      beta = beta_values,
      psi_d = psi_d_values,
      psi_l = psi_l_values,
      nu = nu_values,
      theta_d = theta_d_values,
      theta_l = theta_l_values,
      mu0 = mu0_values,
      sigma0_d = sigma0_d_values,
      sigma0_l = sigma0_l_values
    ),
    FUN = function(x) {
      if (is.list(x = x)) {
        x
      } else {
        list(x)
      }
    }
  )
  # the blocks whose values differ between ids
  own <- names(x = values)[lengths(x = values) > 1L]
  own <- setdiff(
    x = own,
    y = if (isTRUE(x = center)) {
      "alpha"
    } else {
      "mu"
    }
  )
  values <- lapply(
    X = values,
    FUN = rep,
    length.out = n
  )
  stationary <- isTRUE(x = sigma0_func) || isTRUE(x = mu0_func) ||
    isTRUE(x = stable)
  # the blocks whose values can be put in a copy:
  # one matrix holds them as they are
  direct <- c(
    "mu",
    "alpha",
    if (!isTRUE(x = stable)) {
      "beta"
    },
    if (!isTRUE(x = psi_fixed) && !isTRUE(x = stable)) {
      c(
        if (!isTRUE(x = psi_d_equal)) {
          "psi_d"
        },
        if (!isTRUE(x = psi_diag)) {
          "psi_l"
        }
      )
    },
    if (!isTRUE(x = theta_fixed)) {
      c(
        if (!isTRUE(x = theta_d_equal)) {
          "theta_d"
        },
        if (!isTRUE(x = theta_diag)) {
          "theta_l"
        }
      )
    }
  )
  Values <- function(i) {
    # the values of id i for a copy, or NULL when it needs a full build
    out <- NULL
    if (all(own %in% direct)) {
      out <- lapply(
        X = stats::setNames(object = own, nm = own),
        FUN = function(block) {
          x <- values[[block]][[i]]
          size <- if (block %in% c("beta", "psi_l", "theta_l")) {
            k * k
          } else {
            k
          }
          if (
            is.numeric(x = x) && length(x = x) == size &&
              all(is.finite(x = x))
          ) {
            if (block == "beta") {
              x <- .FitVARMxIDBetaValues(
                k = k,
                fixed = beta_fixed,
                free = beta_free,
                values = x,
                ct = ct,
                stationary = stationary
              )
            }
            x
          } else {
            NULL
          }
        }
      )
      if (any(vapply(X = out, FUN = is.null, FUN.VALUE = logical(1)))) {
        out <- NULL
      }
    }
    out
  }
  Build <- function(i) {
    # the full model of id i
    beta <- .FitVARMxIDBeta(
      k = k,
      statenames = statenames,
      beta_fixed = beta_fixed,
      beta_free = beta_free,
      beta_values = values$beta[[i]],
      beta_lbound = beta_lbound,
      beta_ubound = beta_ubound,
      ct = ct,
      stationary = stationary
    )
    if (isTRUE(x = stable)) {
      # the starting value of psi, for the stable map
      d <- values$psi_d[[i]]
      l <- values$psi_l[[i]]
      if (is.null(x = d)) {
        d <- rep(x = log(x = expm1(x = 1)), times = k)
      }
      if (is.null(x = l) || isTRUE(x = psi_diag)) {
        l <- matrix(data = 0, nrow = k, ncol = k)
      }
      l <- diag(x = k) + l * lower.tri(x = l)
      beta <- .FitVARMxIDBetaStable(
        beta = beta,
        k = k,
        statenames = statenames,
        ct = ct,
        psi = l %*% diag(x = .MxHelperSoftplus(x = d), nrow = k) %*% t(x = l)
      )
    }
    if (isTRUE(x = center)) {
      mean_str <- .FitVARMxIDMu(
        k = k,
        statenames = statenames,
        mu_fixed = mu_fixed,
        mu_free = mu_free,
        mu_values = values$mu[[i]],
        mu_lbound = mu_lbound,
        mu_ubound = mu_ubound,
        ct = ct
      )
    } else {
      mean_str <- .FitVARMxIDAlpha(
        k = k,
        statenames = statenames,
        alpha_fixed = alpha_fixed,
        alpha_free = alpha_free,
        alpha_values = values$alpha[[i]],
        alpha_lbound = alpha_lbound,
        alpha_ubound = alpha_ubound,
        ct = ct
      )
    }
    blocks <- list(
      lambda = .FitVARMxIDLambda(
        k = k,
        observed = observed,
        statenames = statenames
      ),
      nu = .FitVARMxIDNu(
        k = k,
        observed = observed,
        nu_fixed = nu_fixed,
        nu_free = nu_free,
        nu_values = values$nu[[i]],
        nu_lbound = nu_lbound,
        nu_ubound = nu_ubound
      ),
      psi = .FitVARMxIDPsi(
        k = k,
        statenames = statenames,
        psi_diag = psi_diag,
        psi_fixed = psi_fixed,
        psi_d_free = psi_d_free,
        psi_d_values = values$psi_d[[i]],
        psi_d_lbound = psi_d_lbound,
        psi_d_ubound = psi_d_ubound,
        psi_d_equal = psi_d_equal,
        psi_l_free = psi_l_free,
        psi_l_values = values$psi_l[[i]],
        psi_l_lbound = psi_l_lbound,
        psi_l_ubound = psi_l_ubound
      ),
      theta = .FitVARMxIDTheta(
        k = k,
        observed = observed,
        theta_diag = theta_diag,
        theta_fixed = theta_fixed,
        theta_d_free = theta_d_free,
        theta_d_values = values$theta_d[[i]],
        theta_d_lbound = theta_d_lbound,
        theta_d_ubound = theta_d_ubound,
        theta_d_equal = theta_d_equal,
        theta_l_free = theta_l_free,
        theta_l_values = values$theta_l[[i]],
        theta_l_lbound = theta_l_lbound,
        theta_l_ubound = theta_l_ubound
      ),
      mu0 = .FitVARMxIDMu0(
        k = k,
        statenames = statenames,
        mu0_fixed = mu0_fixed,
        mu0_func = mu0_func,
        mu0_free = mu0_free,
        mu0_values = values$mu0[[i]],
        mu0_lbound = mu0_lbound,
        mu0_ubound = mu0_ubound,
        ct = ct
      ),
      sigma0 = .FitVARMxIDSigma0(
        k = k,
        statenames = statenames,
        sigma0_diag = sigma0_diag,
        sigma0_fixed = sigma0_fixed,
        sigma0_func = sigma0_func,
        sigma0_d_free = sigma0_d_free,
        sigma0_d_values = values$sigma0_d[[i]],
        sigma0_d_lbound = sigma0_d_lbound,
        sigma0_d_ubound = sigma0_d_ubound,
        sigma0_d_equal = sigma0_d_equal,
        sigma0_l_free = sigma0_l_free,
        sigma0_l_values = values$sigma0_l[[i]],
        sigma0_l_lbound = sigma0_l_lbound,
        sigma0_l_ubound = sigma0_l_ubound,
        ct = ct
      ),
      covariate = .FitVARMxIDX(),
      sigma = .FitVARMxIDSigma(
        k = k,
        statenames = statenames,
        ct = ct
      ),
      algebras = .FitVARMxIDAlgebras(
        k = k
      )
    )
    # an error while building one id marks that id only
    tryCatch(
      expr = do.call(
        what = .FitVARMxIDModelID,
        args = c(
          list(
            id = ids[i],
            data = data[rows[[i]], , drop = FALSE],
            observed = observed,
            ct = ct,
            time = time,
            beta = beta,
            mean_str = mean_str
          ),
          blocks
        )
      ),
      error = function(e) {
        e
      }
    )
  }
  model <- vector(mode = "list", length = n)
  template <- NULL
  for (i in seq_len(length.out = n)) {
    own_values <- Values(i = i)
    if (!is.null(x = template) && !is.null(x = own_values)) {
      # NULL when the copy fails: the full build gives the error
      model[[i]] <- .FitVARMxIDCopy(
        model = template,
        id = ids[i],
        data = data[rows[[i]], , drop = FALSE],
        values = own_values,
        ct = ct
      )
    }
    if (is.null(x = model[[i]])) {
      model[[i]] <- Build(i = i)
      if (
        is.null(x = template) && !is.null(x = own_values) &&
          inherits(x = model[[i]], what = "MxModel")
      ) {
        template <- model[[i]]
      }
    }
  }
  names(x = model) <- ids
  model
}
