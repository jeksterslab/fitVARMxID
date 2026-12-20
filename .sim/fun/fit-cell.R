# the fits of one cell, a named list; dt-panel: one call for every person
# ("joint"), then one call per person ("alone")
FitCell <- function(data,
                    condition,
                    seed) {
  if (is.null(x = condition$people)) {
    out <- lapply(
      X = condition$fits,
      FUN = function(x) {
        FitOne(data = data, condition = condition, args = x, seed = seed)
      }
    )
  } else {
    ids <- seq_along(along.with = condition$people)
    args <- condition$fits$center
    joint <- FitOne(
      data = data,
      condition = condition,
      args = args,
      seed = seed,
      id = ids
    )
    alone <- lapply(
      X = ids,
      FUN = function(id) {
        FitOne(
          data = data[data$id == id, ],
          condition = condition,
          args = args,
          seed = seed,
          id = id
        )
      }
    )
    out <- c(joint, alone)
    names(x = out) <- rep(x = c("joint", "alone"), each = length(x = ids))
  }
  out
}
