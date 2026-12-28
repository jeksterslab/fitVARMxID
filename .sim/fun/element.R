# the element of a list of matrices with the name of coef()
Element <- function(par,
                    name) {
  at <- as.integer(
    x = strsplit(
      x = gsub(pattern = "^.*\\[|\\]$", replacement = "", x = name),
      split = ",",
      fixed = TRUE
    )[[1]]
  )
  as.matrix(
    x = par[[sub(pattern = "\\[.*$", replacement = "", x = name)]]
  )[at[1], at[2]]
}
