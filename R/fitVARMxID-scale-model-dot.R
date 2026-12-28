.FitVARMxIDScaleModel <- function(model) {
  # the factors of the reported parameters stored in a model
  # (see .FitVARMxIDScaleNames()); NULL when the model is in the units
  # of the data
  out <- NULL
  if (inherits(x = model, what = "MxModel")) {
    mat <- model@matrices$parameter_scale
    if (!is.null(x = mat)) {
      out <- stats::setNames(
        object = c(mat@values),
        nm = rownames(x = mat@values)
      )
    }
  }
  out
}
