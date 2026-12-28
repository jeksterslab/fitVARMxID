.FitVARMxIDScaleID <- function(scale,
                               i,
                               unit = FALSE) {
  # the units of one id (`i`: its name) from .FitVARMxIDScale():
  # `observed`, one per variable, and `time`.
  # `unit = TRUE`: the units of the data of the id, also when the model
  # is fitted in the units of the data (for the default bounds).
  # NULL stays NULL (the units of the data)
  if (is.null(x = scale)) {
    NULL
  } else {
    i <- match(
      x = as.character(x = i),
      table = rownames(x = scale$observed)
    )
    if (unit) {
      scale <- scale$unit
    }
    list(
      observed = scale$observed[i, ],
      time = scale$time[[i]]
    )
  }
}
