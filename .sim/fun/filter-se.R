# standard errors from the Hessian of `fn` (a -2LL with its minimum `value`
# at `at`). The steps are 0.01 conditional standard errors, from the
# curvature of `fn` along each parameter: nothing comes from a fit.
# NA if the Hessian is not positive definite or `fn` is not finite near `at`
FilterSE <- function(at,
                     fn,
                     value) {
  step <- vapply(
    X = seq_along(along.with = at),
    FUN = function(i) {
      h <- 1e-3 * max(abs(x = at[i]), 0.1)
      up <- replace(x = at, list = i, values = at[i] + h)
      down <- replace(x = at, list = i, values = at[i] - h)
      0.01 * sqrt(x = 2 * h^2 / max(fn(up) - 2 * value + fn(down), 0))
    },
    FUN.VALUE = numeric(length = 1)
  )
  out <- stats::setNames(
    object = rep(x = NA_real_, times = length(x = at)),
    nm = names(x = at)
  )
  if (all(is.finite(x = step))) {
    out[] <- tryCatch(
      expr = {
        hessian <- stats::optimHess(
          par = at,
          fn = fn,
          control = list(ndeps = step)
        )
        diag(x = chol2inv(x = chol(x = 0.5 * hessian)))^0.5
      },
      error = function(e) {
        NA_real_
      }
    )
  }
  out
}
