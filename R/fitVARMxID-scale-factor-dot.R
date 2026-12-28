.FitVARMxIDScaleFactor <- function(name,
                                   scale) {
  # what one matrix of the model (`name`) in internal units is multiplied
  # by to be in the units of the data: a vector, or a k by k matrix.
  # With y = s * y* and t = u * t* (u = 1 in discrete time):
  # beta = s_i / s_j / u, alpha = s_i / u, psi = s_i * s_j / u
  s <- unname(obj = scale$observed)
  u <- scale$time
  switch(
    EXPR = name,
    mu = s,
    nu = s,
    mu0 = s,
    alpha = s / u,
    beta = outer(X = s, Y = 1 / s) / u,
    psi = outer(X = s, Y = s) / u,
    theta = outer(X = s, Y = s),
    sigma0 = outer(X = s, Y = s),
    stop("Unknown matrix: ", name)
  )
}
