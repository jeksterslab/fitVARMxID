.FitVARMxIDParIdx <- function(parnames,
                              mu,
                              alpha,
                              beta,
                              nu,
                              psi,
                              theta) {
  # labels are `name[i,j]`;
  # match the name exactly so that `mu` does not select `mu0`;
  # `mu0` and `sigma0` are initial conditions, never reported
  select <- vapply(
    X = list(
      mu = mu,
      alpha = alpha,
      beta = beta,
      psi = psi,
      nu = nu,
      theta = theta
    ),
    FUN = isTRUE,
    FUN.VALUE = logical(length = 1)
  )
  idx <- lapply(
    X = names(x = select)[select],
    FUN = function(name) {
      grep(
        pattern = paste0(
          "^",
          name,
          "(\\[|_)"
        ),
        x = parnames
      )
    }
  )
  as.integer(
    x = unlist(x = idx)
  )
}
