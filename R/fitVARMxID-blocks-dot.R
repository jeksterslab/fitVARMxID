#' Translate the Blocks of FitVARMxID to the Internal Arguments
#'
#' Maps the structure arguments (`noise`, `error`, `initial`)
#' and the lists by block (`free`, `values`, `lbound`, `ubound`, `equal`)
#' of [FitVARMxID()] to the internal arguments
#' named by the Greek letters of the model
#' (`mu_*`, `alpha_*`, `beta_*`, `psi_*`, `nu_*`, `theta_*`,
#' `mu0_*`, `sigma0_*`; the initial condition is never estimated).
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
#' @param scale List of the units of each id from `.FitVARMxIDScale()`,
#'   or `NULL` for the units of the data and the default bounds.
#'   The values and the bounds are converted to the units of each id:
#'   a list with one element per id where the ids differ.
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
                              equal,
                              scale = NULL) {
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
  .CheckFitVARMxIDShapes(
    k = k,
    free = free,
    lbound = lbound,
    ubound = ubound,
    equal = equal
  )
  # internal units ------------------------------------------------------------
  # the units differ by id: what depends on them is worked out once for
  # each set of units (`scale$key`) and given as a list, one element
  # per id; with one set of units, as one value for every id
  scaled <- .FitVARMxIDScaleIsOn(
    scale = scale
  )
  greek <- c(
    setpoint = "mu",
    intercept = "alpha",
    effects = "beta",
    noise = "psi",
    obs_intercept = "nu",
    error = "theta",
    init_mean = "mu0",
    init_cov = "sigma0"
  )
  covariances <- c("noise", "error", "init_cov")
  if (!is.null(x = scale)) {
    key <- scale$key
    first <- match(
      x = seq_len(length.out = max(key, 0L)),
      table = key
    )
  }
  ByKey <- function(fun) {
    out <- lapply(
      X = first,
      FUN = fun
    )
    if (length(x = out) == 1L) {
      out[[1L]]
    } else {
      out[key]
    }
  }
  Factor <- function(block,
                     i,
                     unit = FALSE) {
    # what `block` of id `i` in internal units is multiplied by
    # to be in the units of the data
    .FitVARMxIDScaleFactor(
      name = greek[[block]],
      scale = .FitVARMxIDScaleID(
        scale = scale,
        i = rownames(x = scale$observed)[i],
        unit = unit
      )
    )
  }
  Variances <- function(block,
                        i,
                        unit = FALSE) {
    # the variances of a covariance block of id `i` that are 1 in
    # internal units, in the units of the data
    diag(
      x = Factor(
        block = block,
        i = i,
        unit = unit
      )
    )
  }
  if (scaled) {
    Convert <- function(x,
                        blocks) {
      for (block in intersect(x = names(x = x), y = blocks)) {
        x_block <- x[[block]]
        if (!is.null(x = x_block)) {
          One <- function(value,
                          i) {
            .FitVARMxIDScaleValues(
              x = value,
              factor = Factor(
                block = block,
                i = i
              ),
              recycle = !(block %in% covariances)
            )
          }
          if (!is.list(x = x_block)) {
            x_block <- list(x_block)
          }
          if (length(x = x_block) == 1L) {
            x_block <- ByKey(
              fun = function(i) {
                One(value = x_block[[1L]], i = i)
              }
            )
          } else if (length(x = x_block) == length(x = key)) {
            x_block <- lapply(
              X = seq_along(along.with = key),
              FUN = function(i) {
                One(value = x_block[[i]], i = i)
              }
            )
          }
          # a list of another length stays as it is, for the checks
          x[block] <- list(x_block)
        }
      }
      x
    }
    # the bounds of the variances: see Bound()
    means <- setdiff(
      x = names(x = greek),
      y = covariances
    )
    values <- Convert(x = values, blocks = names(x = greek))
    lbound <- Convert(x = lbound, blocks = means)
    ubound <- Convert(x = ubound, blocks = means)
  }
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
                  block,
                  diag_struct,
                  fixed) {
    if (is.list(x = x)) {
      out <- lapply(
        X = x,
        FUN = Ldl,
        block = block,
        diag_struct = diag_struct,
        fixed = fixed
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
      if (diag_struct) {
        # a diagonal block: the variances as given,
        # not those of the decomposition of the full matrix
        if (fixed && any(x[row(x = x) != col(x = x)] != 0)) {
          stop(
            paste0(
              "`values$",
              block,
              "` has covariances, but `",
              block,
              " = \"diag\"` fixes them at zero: give a diagonal matrix."
            )
          )
        }
        x <- diag(x = diag(x = x), nrow = k)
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
                    which,
                    free_val) {
    User <- function(x,
                     i) {
      # the bound of the user for id `i`, for the diagonal parameters
      if (scaled) {
        x <- .FitVARMxIDScaleBound(
          x = x,
          variances = Variances(block = block, i = i),
          block = block,
          which = which,
          free_val = free_val,
          id = rownames(x = scale$observed)[i]
        )
      } else if (which == "ubound" && any(x >= 700, na.rm = TRUE)) {
        stop(
          "`ubound$",
          block,
          "` must be less than 700."
        )
      }
      .MxHelperVarBound(
        p = k,
        val = x,
        free_val = free_val,
        arg = paste0(which, "$", block)
      )
    }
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
      out <- x
    }
    if (is.null(x = scale)) {
      if (!is.null(x = out)) {
        out <- User(x = out, i = NULL)
      }
    } else if (which == "ubound" || !is.null(x = out)) {
      given <- out
      out <- ByKey(
        fun = function(i) {
          d <- NULL
          if (!is.null(x = given)) {
            d <- User(x = given, i = i)
          }
          if (which == "ubound") {
            # the default: 100 times the variance of the variable
            # of the id, which is about 100 in internal units
            top <- if (scaled) {
              rep(x = 100, times = k)
            } else {
              .MxHelperInvSoftplus(
                x = 100 * Variances(block = block, i = i, unit = TRUE)
              )
            }
            if (is.null(x = d)) {
              d <- top
            } else {
              d[is.na(x = d)] <- top[is.na(x = d)]
            }
          }
          d
        }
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
    # the variances whose bounds are used (NULL: all)
    var_free <- if (isTRUE(x = fixed)) {
      FALSE
    } else {
      d_free
    }
    d_values <- NULL
    l_values <- NULL
    if (!is.null(x = values[[block]])) {
      ldl <- Ldl(
        x = values[[block]],
        block = block,
        diag_struct = diag_struct,
        fixed = isTRUE(x = fixed) || !all(d_free)
      )
      d_values <- ldl$d
      l_values <- ldl$l
    } else if (scaled && any(d_free) && !all(d_free)) {
      # a variance fixed without a value is 1 in the units of the data
      d_values <- ByKey(
        fun = function(i) {
          d <- rep(x = log(x = expm1(x = 1)), times = k)
          d[!d_free] <- .MxHelperInvSoftplus(
            x = 1 / Variances(block = block, i = i)
          )[!d_free]
          d
        }
      )
    }
    out <- list(
      diag_struct,
      fixed,
      d_free,
      d_values,
      Bound(
        x = lbound[[block]],
        block = block,
        which = "lbound",
        free_val = var_free
      ),
      Bound(
        x = ubound[[block]],
        block = block,
        which = "ubound",
        free_val = var_free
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
  # the initial condition is never estimated: the stationary mean and
  # covariance matrix (functions of the parameters), or fixed values
  init_func <- identical(x = initial, y = "stationary")
  sigma0 <- list(
    sigma0_d_values = NULL,
    sigma0_l_values = NULL
  )
  if (!is.null(x = values$init_cov)) {
    ldl <- Ldl(
      x = values$init_cov,
      block = "init_cov",
      diag_struct = FALSE,
      fixed = TRUE
    )
    sigma0$sigma0_d_values <- ldl$d
    sigma0$sigma0_l_values <- ldl$l
  }
  if (identical(x = initial, y = "diffuse")) {
    # a zero mean and 1000 times the variances of the observed variables
    # of the id (spec 2026-12-23-free-initial), in the units the id is
    # fitted in: wide enough not to inform the fit, in any units.
    # Without the data (`scale = NULL`), 1000 times the identity matrix
    if (is.null(x = scale)) {
      wide <- .MxHelperInvSoftplus(
        x = rep(x = 1000, times = k)
      )
    } else {
      wide <- unname(obj = 1000 * scale$variance / scale$observed^2)
      wide[] <- .MxHelperInvSoftplus(
        x = as.vector(x = wide)
      )
      wide <- unname(
        obj = split(x = wide, f = row(x = wide))
      )
      if (length(x = wide) == 1L) {
        wide <- wide[[1L]]
      }
    }
    sigma0$sigma0_d_values <- wide
    sigma0$sigma0_l_values <- matrix(data = 0, nrow = k, ncol = k)
  }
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
    list(
      mu0_func = init_func,
      mu0_values = values$init_mean,
      sigma0_func = init_func
    ),
    sigma0[
      c("sigma0_d_values", "sigma0_l_values")
    ]
  )
}
