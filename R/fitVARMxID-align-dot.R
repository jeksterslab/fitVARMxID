.FitVARMxIDAlign <- function(x,
                             ids) {
  # aligned output (`all = TRUE`): every id in `ids`, in that order,
  # with an NA copy of a converged element (same names and dimensions)
  # for the ids that are not in `x`
  template <- x[[1]]
  template[] <- NA_real_
  out <- lapply(
    X = ids,
    FUN = function(i) {
      if (i %in% names(x = x)) {
        x[[i]]
      } else {
        template
      }
    }
  )
  names(x = out) <- ids
  out
}
