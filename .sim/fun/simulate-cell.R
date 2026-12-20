# the data of one cell: one series, or the series of every person
# with the people in random order
SimulateCell <- function(condition) {
  if (is.null(x = condition$people)) {
    out <- Simulate(condition = condition)
  } else {
    ids <- sample(x = seq_along(along.with = condition$people))
    out <- do.call(
      what = "rbind",
      args = lapply(
        X = ids,
        FUN = function(id) {
          x <- Simulate(condition = Person(condition = condition, id = id))
          x$id <- id
          x
        }
      )
    )
  }
  out
}
