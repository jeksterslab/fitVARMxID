# the results of one id of a fitted object
TakeFit <- function(fit,
                    est,
                    vcov,
                    id) {
  se <- suppressWarnings(expr = sqrt(x = diag(x = vcov)))
  list(
    est = est,
    se = se,
    diagnostics = fit$diagnostics[
      as.character(x = fit$diagnostics$id) == id, ,
      drop = FALSE
    ],
    failure = if (isTRUE(x = fit$converged[[id]])) {
      NA_character_
    } else {
      "nonconvergence"
    },
    message = NA_character_
  )
}
