.FitVARMxIDScaleValues <- function(x,
                                   factor,
                                   recycle = TRUE) {
  # values or bounds of the user in internal units: `x` over `factor`
  # (.FitVARMxIDScaleFactor()); a list has one element per id.
  # `recycle`: one number stands for every element.
  # A wrong shape stays as it is, for the checks that follow
  if (is.list(x = x)) {
    lapply(
      X = x,
      FUN = .FitVARMxIDScaleValues,
      factor = factor,
      recycle = recycle
    )
  } else if (!is.numeric(x = x) || length(x = x) == 0) {
    x
  } else if (length(x = x) == length(x = factor)) {
    x / c(factor)
  } else if (recycle && length(x = x) == 1) {
    c(x) / factor
  } else {
    x
  }
}
