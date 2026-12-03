.FitVARMxIDBoundFixed <- function(x,
                                  label,
                                  at_lb,
                                  control) {
  # TRUE if the rescue passes cannot move this bound:
  # the parameter is excluded from relaxing,
  # it is a protected zero lower bound,
  # or relaxing it as .MxHelperRelaxBoundsAtBounds() does
  # moves it by less than the bound tolerance
  if (label %in% control$relax_exclude) {
    out <- TRUE
  } else {
    fetch <- if (at_lb) {
      "lbound"
    } else {
      "ubound"
    }
    bnd <- OpenMx::omxGetParameters(
      model = x,
      indep = FALSE,
      free = TRUE,
      fetch = fetch
    )[[label]]
    if (!is.finite(x = bnd)) {
      out <- FALSE
    } else if (at_lb && isTRUE(x = control$protect_lb_zero) && bnd == 0) {
      out <- TRUE
    } else {
      grow <- if (at_lb) {
        bnd < 0
      } else {
        bnd > 0
      }
      new_bnd <- if (grow) {
        bnd * control$factor
      } else {
        bnd / control$factor
      }
      tol <- control$abs_bnd_tol +
        control$rel_bnd_tol * max(abs(x = bnd), 1)
      out <- abs(x = new_bnd - bnd) < tol
    }
  }
  out
}
