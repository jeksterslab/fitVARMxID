.FitVARMxIDBetaValues <- function(k,
                                  fixed,
                                  free,
                                  values,
                                  ct,
                                  stationary) {
  # the values of beta: fixed elements exactly as given,
  # free elements as starting values, moved to stability when needed;
  # stationary: the initial condition exists only for a stable beta
  Project <- function(val) {
    if (isTRUE(x = ct)) {
      .MxHelperCTVARBetaValues(
        p = k,
        val = val
      )
    } else {
      .MxHelperDTVARBetaValues(
        p = k,
        val = val
      )
    }
  }
  if (is.null(x = values)) {
    out <- if (isTRUE(x = fixed)) {
      matrix(
        data = 0,
        nrow = k,
        ncol = k
      )
    } else {
      Project(val = NULL)
    }
  } else {
    out <- matrix(
      data = as.numeric(x = values),
      nrow = k,
      ncol = k
    )
  }
  if (!is.matrix(x = out) || !all(is.finite(x = out))) {
    stop(
      "`values$effects` must be ",
      k,
      " by ",
      k,
      " finite numbers.",
      call. = FALSE
    )
  }
  if (isTRUE(x = fixed)) {
    open <- matrix(data = FALSE, nrow = k, ncol = k)
  } else if (is.null(x = free)) {
    open <- matrix(data = TRUE, nrow = k, ncol = k)
  } else {
    open <- matrix(data = as.logical(x = free), nrow = k, ncol = k)
  }
  if (all(open)) {
    out <- Project(val = out)
  } else if (!.FitVARMxIDBetaIsStable(beta = out, ct = ct)) {
    # shrink the free elements only
    done <- FALSE
    for (shrink in seq(from = 0.9, to = 0, by = -0.1)) {
      if (!done && any(open)) {
        new <- out
        new[open] <- shrink * out[open]
        if (isTRUE(x = ct)) {
          diag(x = new)[diag(x = open)] <- diag(x = out)[diag(x = open)] -
            (1 - shrink) * (max(abs(x = out)) * k + 0.1)
        }
        if (.FitVARMxIDBetaIsStable(beta = new, ct = ct)) {
          out <- new
          done <- TRUE
        }
      }
    }
    if (!done && isTRUE(x = stationary)) {
      # with free elements, the search (shrinking them) can miss
      # a stationary matrix that exists
      stop(
        if (any(open)) {
          paste0(
            "`effects` is not stationary, and no stationary start found ",
            "by shrinking its free elements"
          )
        } else {
          "The fixed elements of `effects` are not stationary"
        },
        if (isTRUE(x = ct)) {
          " (an eigenvalue with a real part of 0 or more)"
        } else {
          " (an eigenvalue of modulus 1 or more)"
        },
        ": change `values$effects`, or use an `initial` other than ",
        "`\"stationary\"` and `stable = FALSE`.",
        call. = FALSE
      )
    }
  }
  out
}
