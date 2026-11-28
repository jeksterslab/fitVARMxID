.FitVARMxIDStartsMask <- function(x,
                                  default,
                                  free,
                                  lbound,
                                  ubound) {
  # a data-based start on the parameter scale:
  # elements that are not free keep their default values;
  # free elements are clipped inside finite bounds
  dims <- dim(default)
  n <- length(default)
  if (is.null(free)) {
    free <- rep(x = TRUE, times = n)
  } else {
    free <- rep_len(x = as.logical(free), length.out = n)
  }
  out <- default
  out[free] <- x[free]
  if (!is.null(lbound)) {
    lbound <- rep_len(x = as.numeric(lbound), length.out = n)
    lb <- lbound + 1e-3 * pmax(1, abs(lbound))
    clip <- free & is.finite(lbound) & out < lb
    out[clip] <- lb[clip]
  }
  if (!is.null(ubound)) {
    ubound <- rep_len(x = as.numeric(ubound), length.out = n)
    ub <- ubound - 1e-3 * pmax(1, abs(ubound))
    clip <- free & is.finite(ubound) & out > ub
    out[clip] <- ub[clip]
  }
  dim(out) <- dims
  out
}
