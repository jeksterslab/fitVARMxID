.FitVARMxIDWarn <- function(diagnostics) {
  # one warning for the ids that did not converge (by reason)
  # and one for the variances at their lower bound,
  # at the end of the call, not one per id
  failed <- !diagnostics$converged
  if (any(failed)) {
    counts <- table(diagnostics$reason[failed])
    warning(
      paste0(
        sum(failed),
        " of ",
        length(x = failed),
        " ids did not converge or were skipped (",
        paste0(names(x = counts), ": ", counts, collapse = ", "),
        "); see `converged(fit, details = TRUE)`."
      ),
      call. = FALSE
    )
  }
  bound <- diagnostics$converged & !is.na(x = diagnostics$var_at_bound)
  if (any(bound)) {
    warning(
      paste0(
        sum(bound),
        " converged ids have a variance at its lower bound ",
        "(about zero; its standard error is not usable); ",
        "see `converged(fit, details = TRUE)`."
      ),
      call. = FALSE
    )
  }
  near <- diagnostics$converged & !bound &
    !is.na(x = diagnostics$var_near_zero)
  if (any(near)) {
    warning(
      paste0(
        sum(near),
        " converged ids have a variance estimated near zero: ",
        "if it is zero, their standard errors are too small; ",
        "see `converged(fit, details = TRUE)$var_near_zero`."
      ),
      call. = FALSE
    )
  }
  invisible(x = NULL)
}
