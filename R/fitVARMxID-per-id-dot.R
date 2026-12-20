.FitVARMxIDPerID <- function(args,
                             keep,
                             n) {
  # the per-id lists of values in `args` (one element per id, `n` ids),
  # for the ids `keep` only (positions or a logical vector);
  # one list for every id stays as it is
  for (i in grep(pattern = "_values$", x = names(x = args), value = TRUE)) {
    if (is.list(x = args[[i]]) && length(x = args[[i]]) == n) {
      args[[i]] <- args[[i]][keep]
    }
  }
  args
}
