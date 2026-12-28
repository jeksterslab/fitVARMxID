.FitVARMxIDPerID <- function(args,
                             keep,
                             n) {
  # the per-id lists of values and of bounds in `args` (one element per
  # id, `n` ids), for the ids `keep` only (positions or a logical
  # vector); one list for every id stays as it is
  for (
    i in grep(
      pattern = "_(values|lbound|ubound)$",
      x = names(x = args),
      value = TRUE
    )
  ) {
    if (is.list(x = args[[i]]) && length(x = args[[i]]) == n) {
      args[[i]] <- args[[i]][keep]
    }
  }
  args
}
