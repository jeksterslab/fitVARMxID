.FitVARMxIDIsOLS <- function(object) {
  # TRUE for a fit with method = "ols";
  # objects from fitVARMxID 1.0.6 and earlier have no `method`
  identical(object$args$method, "ols")
}
