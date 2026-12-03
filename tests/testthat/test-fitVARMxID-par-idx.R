## ---- test-fitVARMxID-par-idx
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    parnames <- c(
      "mu[1,1]",
      "mu[2,1]",
      "beta[1,1]",
      "beta[2,1]",
      "psi[1,1]",
      "nu[1,1]",
      "theta[1,1]",
      "mu0[1,1]",
      "sigma0[1,1]",
      "sigma0[2,1]"
    )
    testthat::test_that(
      desc = paste(text, "mu does not select mu0"),
      code = {
        idx <- fitVARMxID:::.FitVARMxIDParIdx(
          parnames = parnames,
          mu = TRUE,
          alpha = FALSE,
          beta = FALSE,
          nu = FALSE,
          psi = FALSE,
          theta = FALSE
        )
        testthat::expect_equal(
          object = parnames[idx],
          expected = c("mu[1,1]", "mu[2,1]")
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "all: no mu0, no sigma0"),
      code = {
        idx <- fitVARMxID:::.FitVARMxIDParIdx(
          parnames = parnames,
          mu = TRUE,
          alpha = TRUE,
          beta = TRUE,
          nu = TRUE,
          psi = TRUE,
          theta = TRUE
        )
        testthat::expect_equal(
          object = parnames[idx],
          expected = c(
            "mu[1,1]",
            "mu[2,1]",
            "beta[1,1]",
            "beta[2,1]",
            "psi[1,1]",
            "nu[1,1]",
            "theta[1,1]"
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "none"),
      code = {
        idx <- fitVARMxID:::.FitVARMxIDParIdx(
          parnames = parnames,
          mu = FALSE,
          alpha = FALSE,
          beta = FALSE,
          nu = FALSE,
          psi = FALSE,
          theta = FALSE
        )
        testthat::expect_equal(
          object = idx,
          expected = integer(length = 0)
        )
      }
    )
  },
  text = "test-fitVARMxID-par-idx"
)
