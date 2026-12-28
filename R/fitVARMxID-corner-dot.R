.FitVARMxIDCorner <- function(fit,
                              observed) {
  # new starting values for a fit that stopped at a variance of zero
  # where the gradient is zero (psi, theta), or NULL when it did not.
  # Corner of the LDL parameterization: when a diagonal element of D
  # reaches zero, the free elements of L below it have no effect:
  # the gradient is zero there,
  # also when the best solution has a positive variance.
  # Plateau of the softplus: near zero the derivative of a variance
  # with respect to its parameter is about the variance itself,
  # so the gradient of the parameter is zero for the optimizer,
  # also when -2LL still falls as the variance grows.
  # The slope of -2LL in the variance is the gradient over that
  # derivative; the element is on a plateau when the first-order
  # gain of the move below is more than 1e-3, and the gradient is
  # below -2e-7: a variance that the optimizer moved to zero has a
  # gradient of numerical noise (1e-8 or less), which the division
  # turns into a large slope.
  # The variance starts again at 10 percent of the variance of its
  # variable, and the elements below it at zero.
  # `observed`: the names of the observed variables, in order
  values <- numeric(length = 0)
  Inside <- function(x, mat, i, j) {
    # within the bounds of the element, if it has any
    min(
      max(x, mat$lbound[i, j], na.rm = TRUE),
      mat$ubound[i, j],
      na.rm = TRUE
    )
  }
  Start <- function(j) {
    0.1 * stats::var(
      x = fit$data$observed[[observed[j]]],
      na.rm = TRUE
    )
  }
  gradient <- tryCatch(
    expr = fit$output$gradient,
    error = function(e) {
      NULL
    }
  )
  for (block in c("psi", "theta")) {
    d <- fit[[paste0(block, "_d")]]
    l <- fit[[paste0(block, "_l")]]
    if (!is.null(x = d) && any(d$free)) {
      zero <- d$free[, 1] &
        .MxHelperSoftplus(x = d$values[, 1]) <= 1e-4
      corner <- zero & !is.null(x = l)
      if (!is.null(x = l)) {
        corner <- zero & colSums(x = l$free) > 0
      }
      plateau <- rep(x = FALSE, times = length(x = zero))
      if (is.numeric(x = gradient) && !is.null(x = names(x = gradient))) {
        for (j in which(x = zero & !corner)) {
          # the gain in -2LL of the move, to first order
          slope <- unname(obj = gradient[d$labels[j, 1]])
          gain <- slope / stats::plogis(q = d$values[j, 1]) * Start(j = j)
          plateau[j] <- isTRUE(x = slope < -2e-7) &&
            isTRUE(x = gain < -1e-3)
        }
      }
      for (j in which(x = corner | plateau)) {
        values[d$labels[j, 1]] <- Inside(
          x = .MxHelperInvSoftplus(x = Start(j = j)),
          mat = d,
          i = j,
          j = 1
        )
        if (!is.null(x = l)) {
          for (i in which(x = l$free[, j])) {
            values[l$labels[i, j]] <- Inside(x = 0, mat = l, i = i, j = j)
          }
        }
      }
    }
  }
  if (length(x = values) > 0) {
    OpenMx::omxSetParameters(
      model = fit,
      labels = names(x = values),
      values = unname(obj = values)
    )
  } else {
    NULL
  }
}
