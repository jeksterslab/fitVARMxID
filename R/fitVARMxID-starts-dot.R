.FitVARMxIDStarts <- function(data,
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
                              theta_fixed,
                              theta_d_free,
                              theta_d_values,
                              theta_d_lbound,
                              theta_d_ubound,
                              theta_d_equal) {
  # data-based starting values per id (start = "data"):
  # only free blocks whose values are NULL get data starts,
  # as lists with one element per id (sorted ids);
  # an id with too few complete pairs gets NULL (the default starts)
  out <- list(
    mu_values = mu_values,
    alpha_values = alpha_values,
    beta_values = beta_values,
    psi_d_values = psi_d_values,
    psi_l_values = psi_l_values,
    theta_d_values = theta_d_values
  )
  fill <- c(
    mu_values = isTRUE(center) && isFALSE(mu_fixed) && is.null(mu_values),
    alpha_values = isFALSE(center) && isFALSE(alpha_fixed) &&
      is.null(alpha_values),
    beta_values = isFALSE(beta_fixed) && is.null(beta_values),
    psi_d_values = isFALSE(psi_fixed) && is.null(psi_d_values),
    psi_l_values = isFALSE(psi_fixed) && isFALSE(psi_diag) &&
      is.null(psi_l_values),
    theta_d_values = isFALSE(theta_fixed) && is.null(theta_d_values)
  )
  if (!any(fill)) {
    # nolint start
    return(out)
    # nolint end
  }
  ids <- sort(
    unique(data[[id]])
  )
  k <- length(observed)
  natural <- lapply(
    X = ids,
    FUN = function(i) {
      rows <- which(data[[id]] == i)
      tryCatch(
        .FitVARMxIDStartsID(
          y = data[rows, observed, drop = FALSE],
          time = if (isTRUE(ct)) {
            data[rows, time]
          } else {
            NULL
          },
          ct = ct,
          theta = fill[["theta_d_values"]]
        ),
        error = function(e) {
          NULL
        }
      )
    }
  )
  # defaults on the parameter scale (today's starts)
  if (isTRUE(ct)) {
    beta_default <- .MxHelperCTVARBetaValues(
      p = k,
      val = NULL
    )
    if (is.null(beta_lbound)) {
      beta_lbound <- NA
    }
    if (is.null(beta_ubound)) {
      beta_ubound <- matrix(
        data = NA,
        nrow = k,
        ncol = k
      )
      diag(beta_ubound) <- -1e-10
    }
  } else {
    beta_default <- .MxHelperDTVARBetaValues(
      p = k,
      val = NULL
    )
    if (is.null(beta_lbound)) {
      beta_lbound <- -2.5
    }
    if (is.null(beta_ubound)) {
      beta_ubound <- 2.5
    }
  }
  d_default <- rep(
    x = log(expm1(1)),
    times = k
  )
  Equal <- function(x, free, equal) {
    # one shared start for equal diagonal elements
    if (isTRUE(equal)) {
      if (is.null(free)) {
        free <- rep(x = TRUE, times = length(x))
      } else {
        free <- rep_len(x = as.logical(free), length.out = length(x))
      }
      if (any(free)) {
        x[free] <- .MxHelperInvSoftplus(
          mean(.MxHelperSoftplus(x[free]))
        )
      }
    }
    x
  }
  Each <- function(fun) {
    lapply(
      X = natural,
      FUN = function(x) {
        if (is.null(x)) {
          NULL
        } else {
          fun(x)
        }
      }
    )
  }
  if (fill[["beta_values"]]) {
    out$beta_values <- Each(
      function(x) {
        .FitVARMxIDStartsMask(
          x = x$beta,
          default = beta_default,
          free = beta_free,
          lbound = beta_lbound,
          ubound = beta_ubound
        )
      }
    )
  }
  if (fill[["mu_values"]]) {
    out$mu_values <- Each(
      function(x) {
        .FitVARMxIDStartsMask(
          x = x$mu,
          default = rep(x = 0, times = k),
          free = mu_free,
          lbound = mu_lbound,
          ubound = mu_ubound
        )
      }
    )
  }
  if (fill[["alpha_values"]]) {
    out$alpha_values <- Each(
      function(x) {
        .FitVARMxIDStartsMask(
          x = x$alpha,
          default = rep(x = 0, times = k),
          free = alpha_free,
          lbound = alpha_lbound,
          ubound = alpha_ubound
        )
      }
    )
  }
  if (is.null(psi_d_lbound)) {
    psi_d_lbound <- -30
  }
  if (is.null(psi_d_ubound)) {
    psi_d_ubound <- 650
  }
  if (fill[["psi_d_values"]] || fill[["psi_l_values"]]) {
    psi_ldl <- Each(
      function(x) {
        if (isTRUE(psi_diag)) {
          ldl <- list(
            d = diag(x$psi),
            s_l = matrix(data = 0, nrow = k, ncol = k)
          )
        } else {
          ldl <- .MxHelperLDL(
            x = x$psi
          )
        }
        if (all(is.finite(ldl$s_l)) && all(ldl$d > 0)) {
          ldl
        } else {
          NULL
        }
      }
    )
    if (fill[["psi_d_values"]]) {
      out$psi_d_values <- lapply(
        X = psi_ldl,
        FUN = function(x) {
          if (is.null(x)) {
            NULL
          } else {
            Equal(
              x = .FitVARMxIDStartsMask(
                x = .MxHelperInvSoftplus(x$d),
                default = d_default,
                free = psi_d_free,
                lbound = psi_d_lbound,
                ubound = psi_d_ubound
              ),
              free = psi_d_free,
              equal = psi_d_equal
            )
          }
        }
      )
    }
    if (fill[["psi_l_values"]]) {
      out$psi_l_values <- lapply(
        X = psi_ldl,
        FUN = function(x) {
          if (is.null(x)) {
            NULL
          } else {
            .FitVARMxIDStartsMask(
              x = x$s_l,
              default = matrix(data = 0, nrow = k, ncol = k),
              free = psi_l_free,
              lbound = NULL,
              ubound = NULL
            )
          }
        }
      )
    }
  }
  if (fill[["theta_d_values"]]) {
    if (is.null(theta_d_lbound)) {
      theta_d_lbound <- -30
    }
    if (is.null(theta_d_ubound)) {
      theta_d_ubound <- 650
    }
    out$theta_d_values <- Each(
      function(x) {
        Equal(
          x = .FitVARMxIDStartsMask(
            x = .MxHelperInvSoftplus(x$theta),
            default = d_default,
            free = theta_d_free,
            lbound = theta_d_lbound,
            ubound = theta_d_ubound
          ),
          free = theta_d_free,
          equal = theta_d_equal
        )
      }
    )
  }
  out
}
