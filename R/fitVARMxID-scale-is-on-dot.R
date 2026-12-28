.FitVARMxIDScaleIsOn <- function(scale) {
  # TRUE if a unit the model is fitted in is not 1
  # (NULL: the units of the data), for one id or for all
  !is.null(x = scale) &&
    (any(scale$observed != 1) || any(scale$time != 1))
}
