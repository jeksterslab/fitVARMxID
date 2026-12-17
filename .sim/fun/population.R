# the population value of each parameter that coef() names
Population <- function(condition,
                       parameter) {
  block <- sub(pattern = "\\[.*$", replacement = "", x = parameter)
  index <- sub(pattern = "^.*\\[(.*)\\]$", replacement = "\\1", x = parameter)
  index <- strsplit(x = index, split = ",", fixed = TRUE)
  out <- vapply(
    X = seq_along(along.with = parameter),
    FUN = function(i) {
      ij <- as.integer(x = index[[i]])
      as.matrix(x = condition[[block[i]]])[ij[1], ij[2]]
    },
    FUN.VALUE = numeric(length = 1)
  )
  names(x = out) <- parameter
  out
}
