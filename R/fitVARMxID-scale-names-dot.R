.FitVARMxIDScaleNames <- function(parnames,
                                  scale) {
  # .FitVARMxIDScaleFactor() for the reported parameters (`name[i,j]`)
  pattern <- "^([a-z0-9]+)\\[([0-9]+),([0-9]+)\\]$"
  stopifnot(
    all(grepl(pattern = pattern, x = parnames))
  )
  name <- sub(pattern = pattern, replacement = "\\1", x = parnames)
  i <- as.integer(x = sub(pattern = pattern, replacement = "\\2", x = parnames))
  j <- as.integer(x = sub(pattern = pattern, replacement = "\\3", x = parnames))
  out <- vapply(
    X = seq_along(along.with = parnames),
    FUN = function(m) {
      as.matrix(
        x = .FitVARMxIDScaleFactor(
          name = name[m],
          scale = scale
        )
      )[i[m], j[m]]
    },
    FUN.VALUE = numeric(length = 1)
  )
  names(x = out) <- parnames
  out
}
