.CheckConverged <- function(object) {
  if (!any(object$converged)) {
    stop(
      "No id converged; see `converged(object)`."
    )
  }
  invisible(x = TRUE)
}
