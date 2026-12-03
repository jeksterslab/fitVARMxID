.FitVARMxIDStartsMask <- function(x,
                                  default,
                                  free,
                                  lbound,
                                  ubound) {
  # a data-based start on the parameter scale:
  # elements that are not free keep their default values;
  # free elements are clipped inside finite bounds
  dims <- dim(x = default)
  n <- length(x = default)
  if (is.null(x = free)) {
    free <- rep(x = TRUE, times = n)
  } else {
    free <- rep_len(x = as.logical(x = free), length.out = n)
  }
  out <- default
  out[free] <- x[free]
  if (!is.null(x = lbound)) {
    lbound <- rep_len(x = as.numeric(x = lbound), length.out = n)
    lb <- lbound + 1e-3 * pmax(1, abs(x = lbound))
    clip <- free & is.finite(x = lbound) & out < lb
    out[clip] <- lb[clip]
  }
  if (!is.null(x = ubound)) {
    ubound <- rep_len(x = as.numeric(x = ubound), length.out = n)
    ub <- ubound - 1e-3 * pmax(1, abs(x = ubound))
    clip <- free & is.finite(x = ubound) & out > ub
    out[clip] <- ub[clip]
  }
  dim(x = out) <- dims
  out
}
