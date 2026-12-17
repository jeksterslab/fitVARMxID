## ---- test-fitVARMxID-method-args
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    blocks <- list(
      setpoint = TRUE,
      intercept = TRUE,
      effects = TRUE,
      obs_intercept = TRUE,
      noise = TRUE,
      error = TRUE
    )
    MethodArgs <- function(dots = list(),
                           se = NULL,
                           sqrt = FALSE,
                           object = list(se = "model")) {
      fitVARMxID:::.FitVARMxIDMethodArgs(
        object = object,
        dots = dots,
        blocks = blocks,
        se = se,
        sqrt = sqrt
      )
    }
    testthat::test_that(
      desc = paste(text, "role names to Greek switches"),
      code = {
        out <- MethodArgs()
        testthat::expect_true(
          object = all(unlist(x = out[c("mu", "beta", "psi")]))
        )
        testthat::expect_identical(object = out$se, expected = "model")
        testthat::expect_false(object = out$sqrt)
        out <- MethodArgs(object = list())
        testthat::expect_identical(object = out$se, expected = "model")
        out <- MethodArgs(object = list(se = "small"))
        testthat::expect_identical(object = out$se, expected = "small")
      }
    )
    testthat::test_that(
      desc = paste(text, "removed arguments are errors"),
      code = {
        testthat::expect_error(
          object = MethodArgs(dots = list(psi = FALSE, beta = FALSE)),
          regexp = "`psi` was removed.*use `noise`.\n`beta` was removed"
        )
        testthat::expect_error(
          object = MethodArgs(dots = list(FALSE)),
          regexp = "must be named"
        )
        testthat::expect_error(
          object = MethodArgs(se = TRUE),
          regexp = "use `sqrt`"
        )
        testthat::expect_error(
          object = MethodArgs(se = "robust"),
          regexp = "was removed in fitVARMxID 1.1.1"
        )
        testthat::expect_error(object = MethodArgs(se = "other"))
      }
    )
  },
  text = "test-fitVARMxID-method-args"
)
