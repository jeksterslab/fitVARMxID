#' Translate the Blocks of FitVARMxID to the Internal Arguments
#'
#' Maps the structure arguments (`noise`, `error`, `initial`)
#' and the lists by block (`free`, `values`, `lbound`, `ubound`, `equal`)
#' of [FitVARMxID()] to the internal arguments
#' named by the Greek letters of the model
#' (`mu_*`, `alpha_*`, `beta_*`, `psi_*`, `nu_*`, `theta_*`,
#' `mu0_*`, `sigma0_*`).
#' Runs once per call, before the per-id dispatch.
#' Covariance blocks are given on the covariance scale
#' and converted to the LDL parameters
#' (`*_d_*` on the inverse softplus scale, `*_l_*` the strict lower triangle).
#'
#' @param k Positive integer. Number of observed variables.
#' @param center Logical. See [FitVARMxID()].
#' @param noise,error,initial Character strings. See [FitVARMxID()].
#' @param free,values,lbound,ubound,equal Lists by block.
#'   See [FitVARMxID()].
#'
#' @return A named list of the internal arguments.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.FitVARMxIDBlocks <- function(k,
                              center,
                              noise,
                              error,
                              initial,
                              free,
                              values,
                              lbound,
                              ubound,
                              equal) {
  .CheckFitVARMxIDBlocks(
    center = center,
    error = error,
    initial = initial,
    free = free,
    values = values,
    lbound = lbound,
    ubound = ubound,
    equal = equal
  )
  # mean and effects blocks ---------------------------------------------------
  Mean <- function(block,
                   prefix,
                   fixed) {
    free_x <- free[[block]]
    free_val <- NULL
    if (!is.null(x = free_x)) {
      if (length(x = free_x) == 1 && !is.matrix(x = free_x)) {
        fixed <- !free_x
      } else {
        fixed <- !any(free_x)
        free_val <- free_x
      }
    }
    out <- list(
      fixed,
      free_val,
      values[[block]],
      lbound[[block]],
      ubound[[block]]
    )
    names(x = out) <- paste0(
      prefix,
      c("_fixed", "_free", "_values", "_lbound", "_ubound")
    )
    out
  }
  # covariance blocks ---------------------------------------------------------
  Ldl <- function(x,
                  block) {
    if (is.list(x = x)) {
      out <- lapply(
        X = x,
        FUN = Ldl,
        block = block
      )
      out <- list(
        d = lapply(
          X = out,
          FUN = function(i) {
            i$d
          }
        ),
        l = lapply(
          X = out,
          FUN = function(i) {
            i$l
          }
        )
      )
    } else {
      x <- as.matrix(x = x)
      pd <- is.numeric(x = x) && all(dim(x = x) == k) &&
        all(is.finite(x = x)) &&
        isSymmetric(object = unname(obj = x)) &&
        !inherits(
          x = try(
            expr = chol(x = x),
            silent = TRUE
          ),
          what = "try-error"
        )
      if (!pd) {
        stop(
          paste0(
            "`values$",
            block,
            "` must be a ",
            k,
            " by ",
            k,
            " symmetric positive definite covariance matrix ",
            "(or a list of them, one per `id`)."
          )
        )
      }
      ldl <- .MxHelperLDL(
        x = x
      )
      out <- list(
        d = ldl$uc_d,
        l = ldl$s_l
      )
    }
    out
  }
  Bound <- function(x,
                    block,
                    which) {
    out <- NULL
    if (!is.null(x = x)) {
      if (is.matrix(x = x)) {
        off <- x[row(x = x) != col(x = x)]
        if (any(!is.na(x = off))) {
          stop(
            paste0(
              "`",
              which,
              "$",
              block,
              "` bounds the variances only: ",
              "give a vector of length ",
              k,
              " (or a matrix with `NA` off the diagonal)."
            )
          )
        }
        x <- diag(x = x)
      }
      x <- rep_len(x = x, length.out = k)
      if (any(!is.na(x = x) & x <= 0)) {
        stop(
          paste0(
            "`",
            which,
            "$",
            block,
            "` must be positive (variances)."
          )
        )
      }
      out <- rep(x = NA_real_, times = k)
      out[!is.na(x = x)] <- .MxHelperInvSoftplus(
        x = x[!is.na(x = x)]
      )
    }
    out
  }
  Cov <- function(block,
                  prefix,
                  fixed,
                  diag_struct) {
    free_x <- free[[block]]
    d_free <- NULL
    l_free <- NULL
    if (!is.null(x = free_x)) {
      if (length(x = free_x) == 1 && !is.matrix(x = free_x)) {
        fixed <- !free_x
      } else {
        ok <- is.matrix(x = free_x) && all(dim(x = free_x) == k) &&
          isSymmetric(object = unname(obj = free_x))
        if (!ok) {
          stop(
            paste0(
              "`free$",
              block,
              "` must be `TRUE`, `FALSE`, ",
              "or a ",
              k,
              " by ",
              k,
              " symmetric logical matrix."
            )
          )
        }
        fixed <- !any(free_x)
        d_free <- diag(x = free_x)
        l_free <- free_x
      }
    }
    d_values <- NULL
    l_values <- NULL
    if (!is.null(x = values[[block]])) {
      ldl <- Ldl(
        x = values[[block]],
        block = block
      )
      d_values <- ldl$d
      l_values <- ldl$l
    }
    out <- list(
      diag_struct,
      fixed,
      d_free,
      d_values,
      Bound(
        x = lbound[[block]],
        block = block,
        which = "lbound"
      ),
      Bound(
        x = ubound[[block]],
        block = block,
        which = "ubound"
      ),
      isTRUE(x = equal[[block]]),
      l_free,
      l_values,
      NULL,
      NULL
    )
    names(x = out) <- paste0(
      prefix,
      c(
        "_diag", "_fixed", "_d_free", "_d_values", "_d_lbound",
        "_d_ubound", "_d_equal", "_l_free", "_l_values", "_l_lbound",
        "_l_ubound"
      )
    )
    out
  }
  # structure -----------------------------------------------------------------
  theta <- Cov(
    block = "error",
    prefix = "theta",
    fixed = identical(x = error, y = "none"),
    diag_struct = !identical(x = error, y = "full")
  )
  if (identical(x = error, y = "none")) {
    # fixed at zero (jitter 1e-10)
    theta$theta_diag <- TRUE
  }
  init <- switch(
    EXPR = initial,
    stationary = list(fixed = TRUE, func = TRUE),
    diffuse = list(fixed = TRUE, func = FALSE),
    values = list(fixed = TRUE, func = FALSE),
    free = list(fixed = FALSE, func = FALSE)
  )
  mu0 <- Mean(
    block = "init_mean",
    prefix = "mu0",
    fixed = init$fixed
  )
  sigma0 <- Cov(
    block = "init_cov",
    prefix = "sigma0",
    fixed = init$fixed,
    diag_struct = FALSE
  )
  psi <- Cov(
    block = "noise",
    prefix = "psi",
    fixed = FALSE,
    diag_struct = identical(x = noise, y = "diag")
  )
  c(
    Mean(
      block = "setpoint",
      prefix = "mu",
      fixed = FALSE
    ),
    Mean(
      block = "intercept",
      prefix = "alpha",
      fixed = FALSE
    ),
    Mean(
      block = "effects",
      prefix = "beta",
      fixed = FALSE
    ),
    psi[
      c(
        "psi_diag", "psi_fixed", "psi_d_free", "psi_d_values",
        "psi_d_lbound", "psi_d_ubound", "psi_d_equal", "psi_l_free",
        "psi_l_values", "psi_l_lbound", "psi_l_ubound"
      )
    ],
    Mean(
      block = "obs_intercept",
      prefix = "nu",
      fixed = TRUE
    ),
    theta,
    mu0[
      c("mu0_fixed")
    ],
    list(
      mu0_func = init$func
    ),
    mu0[
      c("mu0_free", "mu0_values", "mu0_lbound", "mu0_ubound")
    ],
    sigma0[
      c("sigma0_fixed")
    ],
    list(
      sigma0_func = init$func
    ),
    sigma0[
      c(
        "sigma0_diag", "sigma0_d_free", "sigma0_d_values",
        "sigma0_d_lbound", "sigma0_d_ubound", "sigma0_d_equal",
        "sigma0_l_free", "sigma0_l_values", "sigma0_l_lbound",
        "sigma0_l_ubound"
      )
    ]
  )
}
