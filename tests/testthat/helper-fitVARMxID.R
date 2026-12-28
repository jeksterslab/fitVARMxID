# Shared test helpers (testthat sources helper-*.R before the tests).
# rProject writes this file once; it is yours after that.

# Slow tests: run on CI and on request, skipped in local builds and on CRAN.
.SkipSlow <- function() {
  testthat::skip_on_cran()
  testthat::skip_if_not(
    condition = Sys.getenv(x = "CI") == "true" ||
      Sys.getenv(x = "RPROJECT_SLOW_TESTS") == "true",
    message = "set RPROJECT_SLOW_TESTS=true to run slow tests"
  )
}

# Proprietary software: never on CI or CRAN, and only where it is found.
.SkipIfMissing <- function(program) {
  testthat::skip_on_cran()
  testthat::skip_on_ci()
  testthat::skip_if(
    condition = Sys.which(names = program) == "",
    message = paste0(program, " is not installed")
  )
}

# A matrix of the fitted model of id `i` in the units of the data.
# The models in `fit$output` are in internal units: y = s * y*, t = u * t*.
# Written out here, not taken from the package, so that it checks it.
.EvalUnits <- function(name,
                       fit,
                       i) {
  s <- unname(obj = fit$scale$observed[i, ])
  u <- fit$scale$time[[i]]
  k <- length(x = s)
  rows <- matrix(data = s, nrow = k, ncol = k)
  columns <- t(x = rows)
  factor <- switch(
    EXPR = name,
    mu = s,
    nu = s,
    mu0 = s,
    alpha = s / u,
    beta = rows / columns / u,
    psi = rows * columns / u,
    theta = rows * columns,
    sigma0 = rows * columns,
    lambda = 1,
    stop("Unknown matrix: ", name)
  )
  c(
    OpenMx::mxEvalByName(
      name = name,
      model = fit$output[[i]]
    )
  ) * c(factor)
}
