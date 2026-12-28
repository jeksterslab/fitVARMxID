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
                                    mu0_func,
                                    mu0_values,
                                    sigma0_func,
                                    sigma0_d_values,
                                    sigma0_l_values,
                                    stable = FALSE,
                                    method = "ml",
                                    scale = NULL) {
  # serial: one model is built in full for each set of units
  # (`scale$key`: the bounds and the factors of `parameter_vec` depend
  # on them); the model of every other id is a copy with its own name,
  # data, and starting values;
  # method = "ols" conditions on the first observation,
  # so the initial condition needs no stationary `effects`
  rows <- .FitVARMxIDRows(
    data = data,
    id = id
  )
  # the models carry the columns they use only (a character column
  # first in the data crashes mxRun())
  columns <- c(
    observed,
    if (isTRUE(x = ct)) {
      time
    }
  )
  Data <- function(i) {
    data[rows[[i]], columns, drop = FALSE]
  }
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
  stationary <- !identical(x = method, y = "ols") && (
    isTRUE(x = sigma0_func) || isTRUE(x = mu0_func) || isTRUE(x = stable)
  )
  if (!("beta" %in% own)) {
    # values of `effects` common to every id: an error stops the call
    .FitVARMxIDBetaValues(
      k = k,
      fixed = beta_fixed,
      free = beta_free,
      values = values$beta[[1L]],
      ct = ct,
      stationary = stationary
    )
  }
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
  At <- function(x,
                 i) {
    # the bound of id i: a list holds one element per id
    if (is.list(x = x)) {
      x[[i]]
    } else {
      x
    }
  }
  # the set of units of each id: one template for each
  if (is.null(x = scale)) {
    units <- rep(x = 1L, times = n)
  } else {
    units <- scale$key[
      match(
        x = as.character(x = ids),
        table = rownames(x = scale$observed)
      )
    ]
  }
  Values <- function(i,
                     t = NULL) {
    # the values of id i for a copy, or NULL when it needs a full build;
    # `t`: the id of the template. Only the blocks whose values differ
    # from those of the template are set (NULL: those that can be put
    # in a copy, to see if id i can be a template)
    out <- NULL
    if (is.null(x = t)) {
      own <- intersect(x = own, y = direct)
    } else {
      own <- own[
        !vapply(
          X = own,
          FUN = function(block) {
            identical(
              x = values[[block]][[i]],
              y = values[[block]][[t]]
            )
          },
          FUN.VALUE = logical(length = 1)
        )
      ]
    }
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
  BuildFull <- function(i) {
    # the full model of id i
    beta <- .FitVARMxIDBeta(
      k = k,
      statenames = statenames,
      beta_fixed = beta_fixed,
      beta_free = beta_free,
      beta_values = values$beta[[i]],
      beta_lbound = At(x = beta_lbound, i = i),
      beta_ubound = At(x = beta_ubound, i = i),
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
        mu_lbound = At(x = mu_lbound, i = i),
        mu_ubound = At(x = mu_ubound, i = i),
        ct = ct
      )
    } else {
      mean_str <- .FitVARMxIDAlpha(
        k = k,
        statenames = statenames,
        alpha_fixed = alpha_fixed,
        alpha_free = alpha_free,
        alpha_values = values$alpha[[i]],
        alpha_lbound = At(x = alpha_lbound, i = i),
        alpha_ubound = At(x = alpha_ubound, i = i),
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
        nu_lbound = At(x = nu_lbound, i = i),
        nu_ubound = At(x = nu_ubound, i = i)
      ),
      psi = .FitVARMxIDPsi(
        k = k,
        statenames = statenames,
        psi_diag = psi_diag,
        psi_fixed = psi_fixed,
        psi_d_free = psi_d_free,
        psi_d_values = values$psi_d[[i]],
        psi_d_lbound = At(x = psi_d_lbound, i = i),
        psi_d_ubound = At(x = psi_d_ubound, i = i),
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
        theta_d_lbound = At(x = theta_d_lbound, i = i),
        theta_d_ubound = At(x = theta_d_ubound, i = i),
        theta_d_equal = theta_d_equal,
        theta_l_free = theta_l_free,
        theta_l_values = values$theta_l[[i]],
        theta_l_lbound = theta_l_lbound,
        theta_l_ubound = theta_l_ubound
      ),
      mu0 = .FitVARMxIDMu0(
        k = k,
        statenames = statenames,
        mu0_func = mu0_func,
        mu0_values = values$mu0[[i]],
        ct = ct
      ),
      sigma0 = .FitVARMxIDSigma0(
        k = k,
        statenames = statenames,
        sigma0_func = sigma0_func,
        sigma0_d_values = values$sigma0_d[[i]],
        sigma0_l_values = values$sigma0_l[[i]],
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
    do.call(
      what = .FitVARMxIDModelID,
      args = c(
        list(
          id = ids[i],
          data = Data(i = i),
          observed = observed,
          ct = ct,
          time = time,
          beta = beta,
          mean_str = mean_str,
          scale = .FitVARMxIDScaleID(
            scale = scale,
            i = ids[i]
          )
        ),
        blocks
      )
    )
  }
  model <- vector(mode = "list", length = n)
  # the template of each set of units, and the id it was built for
  template <- list()
  template_id <- integer(length = 0)
  # the message of the error that stopped the build of each id
  stopped <- rep(x = NA_character_, times = n)
  for (i in seq_len(length.out = n)) {
    # the model of id i: a copy of the template of its units, or a
    # full build when there is no template or the copy fails (NULL);
    # an error while preparing or building one id marks that id only
    model[i] <- list(
      tryCatch(
        expr = {
          unit <- as.character(x = units[i])
          out <- NULL
          if (!is.null(x = template[[unit]])) {
            own_values <- Values(
              i = i,
              t = template_id[[unit]]
            )
            if (!is.null(x = own_values)) {
              out <- .FitVARMxIDCopy(
                model = template[[unit]],
                id = ids[i],
                data = Data(i = i),
                values = own_values,
                ct = ct
              )
            }
          }
          if (is.null(x = out)) {
            out <- BuildFull(i = i)
            if (
              is.null(x = template[[unit]]) && !is.null(x = Values(i = i))
            ) {
              template[[unit]] <- out
              template_id[[unit]] <- i
            }
          }
          out
        },
        error = function(e) {
          stopped[i] <<- conditionMessage(c = e)
          e
        }
      )
    )
  }
  if (!anyNA(x = stopped) && length(x = unique(x = stopped)) == 1L) {
    # the same error for every id: the arguments, not the ids
    stop(
      stopped[1],
      call. = FALSE
    )
  }
  names(x = model) <- ids
  model
}
