.FitVARMxIDRestartKeep <- function(old,
                                   new,
                                   old_ok,
                                   new_ok) {
  # whether the restart from outside a corner of the LDL
  # parameterization replaces the fit:
  # `old`, `new`: the -2LL of the fit and of the restart (NA if none);
  # `old_ok`, `new_ok`: whether each passes the checks.
  # A restart that fails is never kept. When both pass, the restart
  # needs a lower -2LL (by more than 1e-6). When only the restart passes,
  # an equal or lower -2LL (within 1e-6) is enough, and a fit without
  # a -2LL loses.
  if (!isTRUE(x = new_ok) || !isTRUE(x = is.finite(x = new))) {
    FALSE
  } else if (isTRUE(x = old_ok)) {
    isTRUE(x = new < old - 1e-6)
  } else {
    !isTRUE(x = is.finite(x = old)) || new <= old + 1e-6
  }
}
