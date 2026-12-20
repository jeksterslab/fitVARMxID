.FitVARMxIDUserBounds <- function(model,
                                  lbound,
                                  ubound) {
  # labels of the free parameters with a bound given by the user;
  # `lbound`, `ubound`: lists named by the matrix of `model`
  out <- lapply(
    X = names(x = lbound),
    FUN = function(i) {
      mat <- model[[i]]
      given <- c(lbound[[i]], ubound[[i]])
      labels <- character(length = 0)
      if (inherits(x = mat, what = "MxMatrix") && length(x = given) > 0) {
        Given <- function(x) {
          if (is.null(x = x)) {
            FALSE
          } else {
            rep_len(x = !is.na(x = c(x)), length.out = length(x = mat$free))
          }
        }
        hit <- c(mat$free) &
          (Given(x = lbound[[i]]) | Given(x = ubound[[i]]))
        labels <- c(mat$labels)[hit]
      }
      labels
    }
  )
  unique(x = unlist(x = out))
}
