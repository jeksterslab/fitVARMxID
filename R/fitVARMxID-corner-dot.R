.FitVARMxIDCorner <- function(fit,
                              observed) {
  # new starting values for a fit in a corner of the LDL
  # parameterization (psi, theta), or NULL when it is not in one.
  # When a diagonal element of D reaches zero, the free elements of L
  # below it have no effect: the gradient is zero there,
  # also when the best solution has a positive variance.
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
  for (block in c("psi", "theta")) {
    d <- fit[[paste0(block, "_d")]]
    l <- fit[[paste0(block, "_l")]]
    if (!is.null(x = d) && !is.null(x = l) && any(l$free)) {
      corner <- which(
        x = d$free[, 1] &
          .MxHelperSoftplus(x = d$values[, 1]) <= 1e-4 &
          colSums(x = l$free) > 0
      )
      for (j in corner) {
        start <- 0.1 * stats::var(
          x = fit$data$observed[[observed[j]]],
          na.rm = TRUE
        )
        values[d$labels[j, 1]] <- Inside(
          x = .MxHelperInvSoftplus(x = start),
          mat = d,
          i = j,
          j = 1
        )
        for (i in which(x = l$free[, j])) {
          values[l$labels[i, j]] <- Inside(x = 0, mat = l, i = i, j = j)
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
