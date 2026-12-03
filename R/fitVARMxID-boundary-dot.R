.FitVARMxIDBoundary <- function(x,
                                control,
                                allowed_bounds = NULL) {
  # TRUE for a boundary solution that the rescue passes cannot move:
  # an accepted status and a finite -2LL,
  # at least one parameter at a bound that is not allowed,
  # each such bound one that relaxing cannot move
  # (excluded, a protected zero lower bound, or one that
  # .MxHelperRelaxBoundsAtBounds() would move by less than the bound
  # tolerance, as the CT drift diagonal's upper bound -1e-10),
  # the gradient of every parameter off its bounds below grad_tol,
  # and the gradient of every parameter at a bound pointing out of
  # the feasible set (Karush-Kuhn-Tucker, with grad_tol as slack).
  out <- FALSE
  if (inherits(x = x, what = "MxModel")) {
    out <- tryCatch(
      expr = {
        status_ok <- isTRUE(
          x = x$output$status$code %in% control$ok_codes
        )
        fit_ok <- isTRUE(x = is.finite(x = x$output$fit))
        grad <- x$output$gradient
        grad_ok <- is.numeric(x = grad) &&
          length(x = grad) > 0L &&
          !is.null(x = names(x = grad)) &&
          all(is.finite(x = grad))
        res <- FALSE
        if (status_ok && fit_ok && grad_ok) {
          bd <- .MxHelperAtBounds(
            x = x,
            abs_bnd_tol = control$abs_bnd_tol,
            rel_bnd_tol = control$rel_bnd_tol,
            allowed_bounds = allowed_bounds
          )
          nm <- names(x = grad)
          at_lb <- bd$at_lb[nm]
          at_ub <- bd$at_ub[nm]
          actionable <- bd$actionable_lb[nm] | bd$actionable_ub[nm]
          at_bound <- at_lb | at_ub
          if (!anyNA(x = c(at_bound, actionable))) {
            fixed <- vapply(
              X = nm[actionable],
              FUN = function(k) {
                .FitVARMxIDBoundFixed(
                  x = x,
                  label = k,
                  at_lb = isTRUE(x = bd$actionable_lb[k]),
                  control = control
                )
              },
              FUN.VALUE = logical(length = 1)
            )
            res <- any(actionable) &&
              all(fixed) &&
              all(abs(x = grad[!at_bound]) < control$grad_tol) &&
              all(grad[at_lb] > -control$grad_tol) &&
              all(grad[at_ub] < control$grad_tol)
          }
        }
        res
      },
      error = function(e) {
        FALSE
      }
    )
  }
  out
}
