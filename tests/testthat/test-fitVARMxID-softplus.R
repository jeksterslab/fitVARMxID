## ---- test-fitVARMxID-softplus
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(seed = 42)
    testthat::test_that(
      desc = paste(text, "uc_d softplus-transforms back to d"),
      code = {
        A <- matrix(data = stats::rnorm(n = 9), nrow = 3, ncol = 3)
        X <- crossprod(x = A) + diag(x = 1e-6, nrow = 3)
        out <- LDL(x = X)
        testthat::expect_equal(
          object = Softplus(x = out$uc_d),
          expected = out$d,
          tolerance = 1e-10
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "Softplus and InvSoftplus are numerical inverses"),
      code = {
        x <- stats::rnorm(n = 100)
        y <- Softplus(x = x)
        x_rec <- InvSoftplus(x = y)
        testthat::expect_equal(
          object = x_rec,
          expected = x,
          tolerance = 1e-10
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "Softplus output is strictly positive"),
      code = {
        x <- c(-50, -5, 0, 5, 50)
        y <- Softplus(x = x)
        testthat::expect_true(
          object = all(y > 0)
        )
        testthat::expect_true(
          object = all(is.finite(x = y))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "Expect error"),
      code = {
        x <- c(-50, -5, 0, 5, 50)
        testthat::expect_error(
          object = InvSoftplus(x = x)
        )
      }
    )
  },
  text = "test-fitVARMxID-softplus"
)
