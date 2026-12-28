# the results of one fit of Layer 3, in the units of its data; `fit` is NULL
# when there is no fit. A fit that did not converge has no coef()
TakeUnits <- function(fit,
                      message) {
  out <- list(
    est = NULL,
    se = NULL,
    m2ll = NA_real_,
    failure = "error",
    message = message,
    step = NA_character_,
    at_bounds = NA_character_,
    condition_raw = NA_real_,
    condition_unit = NA_real_
  )
  if (!is.null(x = fit)) {
    now <- fit$diagnostics
    out$failure <- if (isTRUE(x = fit$converged[[1]])) {
      NA_character_
    } else {
      "nonconvergence"
    }
    out$message <- NA_character_
    out$m2ll <- now$minus2ll[1]
    out$step <- as.character(x = now$step[1])
    out$at_bounds <- as.character(x = now$at_bounds[1])
    if (is.na(x = out$failure)) {
      out$est <- stats::coef(object = fit)[[1]]
      out$se <- suppressWarnings(
        expr = sqrt(x = diag(x = stats::vcov(object = fit)[[1]]))
      )
    }
    # the Hessian in the units of the fit (internal units if scaled)
    hessian <- fit$output[[1]]$output$hessian
    out$condition_raw <- ConditionNumber(x = hessian, unit = FALSE)
    out$condition_unit <- ConditionNumber(x = hessian, unit = TRUE)
  }
  out
}
