.FitVARMxIDRows <- function(data,
                            id) {
  # the row numbers of each id (sorted ids), from one pass over the data
  ids <- sort(
    x = unique(x = data[[id]])
  )
  split(
    x = seq_len(length.out = nrow(x = data)),
    f = factor(x = data[[id]], levels = ids)
  )
}
