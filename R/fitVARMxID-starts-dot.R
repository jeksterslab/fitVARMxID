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
    mu_values = isTRUE(x = center) && isFALSE(x = mu_fixed) &&
      is.null(x = mu_values),
    alpha_values = isFALSE(x = center) && isFALSE(x = alpha_fixed) &&
      is.null(x = alpha_values),
    beta_values = isFALSE(x = beta_fixed) && is.null(x = beta_values),
    psi_d_values = isFALSE(x = psi_fixed) && is.null(x = psi_d_values),
    psi_l_values = isFALSE(x = psi_fixed) && isFALSE(x = psi_diag) &&
      is.null(x = psi_l_values),
    theta_d_values = isFALSE(x = theta_fixed) && is.null(x = theta_d_values)
  )
  if (any(fill)) {
    k <- length(x = observed)
    natural <- lapply(
      X = unname(
        obj = .FitVARMxIDRows(
          data = data,
          id = id
        )
      ),
      FUN = function(rows) {
        tryCatch(
          expr = .FitVARMxIDStartsID(
            y = data[rows, observed, drop = FALSE],
            time = if (isTRUE(x = ct)) {
              data[[time]][rows]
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
    if (isTRUE(x = ct)) {
      beta_default <- .MxHelperCTVARBetaValues(
        p = k,
        val = NULL
      )
      if (is.null(x = beta_lbound)) {
        beta_lbound <- NA
      }
      if (is.null(x = beta_ubound)) {
        beta_ubound <- matrix(
          data = NA,
          nrow = k,
          ncol = k
        )
        diag(x = beta_ubound) <- -1e-10
      }
    } else {
      beta_default <- .MxHelperDTVARBetaValues(
        p = k,
        val = NULL
      )
      if (is.null(x = beta_lbound)) {
        beta_lbound <- -2.5
      }
      if (is.null(x = beta_ubound)) {
        beta_ubound <- 2.5
      }
    }
    d_default <- rep(
      x = log(x = expm1(x = 1)),
      times = k
    )
    Equal <- function(x, free, equal) {
      # one shared start for equal diagonal elements
      if (isTRUE(x = equal)) {
        if (is.null(x = free)) {
          free <- rep(x = TRUE, times = length(x = x))
        } else {
          free <- rep_len(x = as.logical(x = free), length.out = length(x = x))
        }
        if (any(free)) {
          x[free] <- .MxHelperInvSoftplus(
            x = mean(x = .MxHelperSoftplus(x = x[free]))
          )
        }
      }
      x
    }
    At <- function(x,
                   i) {
      # the bound of id i: a list holds one element per id
      if (is.list(x = x)) {
        x[[i]]
      } else {
        x
      }
    }
    Each <- function(fun,
                     x = natural) {
      lapply(
        X = seq_along(along.with = x),
        FUN = function(i) {
          if (is.null(x = x[[i]])) {
            NULL
          } else {
            fun(x[[i]], i)
          }
        }
      )
    }
    if (fill[["beta_values"]]) {
      out$beta_values <- Each(
        function(x, i) {
          .FitVARMxIDStartsMask(
            x = x$beta,
            default = beta_default,
            free = beta_free,
            lbound = At(x = beta_lbound, i = i),
            ubound = At(x = beta_ubound, i = i)
          )
        }
      )
    }
    if (fill[["mu_values"]]) {
      out$mu_values <- Each(
        function(x, i) {
          .FitVARMxIDStartsMask(
            x = x$mu,
            default = rep(x = 0, times = k),
            free = mu_free,
            lbound = At(x = mu_lbound, i = i),
            ubound = At(x = mu_ubound, i = i)
          )
        }
      )
    }
    if (fill[["alpha_values"]]) {
      out$alpha_values <- Each(
        function(x, i) {
          .FitVARMxIDStartsMask(
            x = x$alpha,
            default = rep(x = 0, times = k),
            free = alpha_free,
            lbound = At(x = alpha_lbound, i = i),
            ubound = At(x = alpha_ubound, i = i)
          )
        }
      )
    }
    if (is.null(x = psi_d_lbound)) {
      psi_d_lbound <- -30
    }
    if (is.null(x = psi_d_ubound)) {
      psi_d_ubound <- 100
    }
    if (fill[["psi_d_values"]] || fill[["psi_l_values"]]) {
      psi_ldl <- Each(
        function(x, i) {
          if (isTRUE(x = psi_diag)) {
            ldl <- list(
              d = diag(x = x$psi),
              s_l = matrix(data = 0, nrow = k, ncol = k)
            )
          } else {
            ldl <- .MxHelperLDL(
              x = x$psi
            )
          }
          if (all(is.finite(x = ldl$s_l)) && all(ldl$d > 0)) {
            ldl
          } else {
            NULL
          }
        }
      )
      if (fill[["psi_d_values"]]) {
        out$psi_d_values <- Each(
          fun = function(x, i) {
            Equal(
              x = .FitVARMxIDStartsMask(
                x = .MxHelperInvSoftplus(x = x$d),
                default = d_default,
                free = psi_d_free,
                lbound = At(x = psi_d_lbound, i = i),
                ubound = At(x = psi_d_ubound, i = i)
              ),
              free = psi_d_free,
              equal = psi_d_equal
            )
          },
          x = psi_ldl
        )
      }
      if (fill[["psi_l_values"]]) {
        out$psi_l_values <- lapply(
          X = psi_ldl,
          FUN = function(x) {
            if (is.null(x = x)) {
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
      if (is.null(x = theta_d_lbound)) {
        theta_d_lbound <- -30
      }
      if (is.null(x = theta_d_ubound)) {
        theta_d_ubound <- 100
      }
      out$theta_d_values <- Each(
        function(x, i) {
          Equal(
            x = .FitVARMxIDStartsMask(
              x = .MxHelperInvSoftplus(x = x$theta),
              default = d_default,
              free = theta_d_free,
              lbound = At(x = theta_d_lbound, i = i),
              ubound = At(x = theta_d_ubound, i = i)
            ),
            free = theta_d_free,
            equal = theta_d_equal
          )
        }
      )
    }
  }
  out
}
