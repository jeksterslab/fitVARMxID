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
      desc = paste(text, "old switches warn once"),
      code = {
        testthat::expect_warning(
          object = out <- MethodArgs(dots = list(psi = FALSE, beta = FALSE)),
          regexp = "`psi` -> `noise`"
        )
        testthat::expect_false(object = out$psi)
        testthat::expect_false(object = out$beta)
        testthat::expect_true(object = out$mu)
      }
    )
    testthat::test_that(
      desc = paste(text, "robust and a logical se"),
      code = {
        testthat::expect_warning(
          object = out <- MethodArgs(dots = list(robust = TRUE)),
          regexp = "robust SEs dropped"
        )
        testthat::expect_identical(object = out$se, expected = "model")
        testthat::expect_warning(
          object = out <- MethodArgs(se = TRUE),
          regexp = "logical `se` -> `sqrt`"
        )
        testthat::expect_true(object = out$sqrt)
        testthat::expect_identical(object = out$se, expected = "model")
        testthat::expect_warning(
          object = out <- MethodArgs(se = "robust"),
          regexp = "robust SEs dropped"
        )
        testthat::expect_identical(object = out$se, expected = "model")
        testthat::expect_error(object = MethodArgs(se = "other"))
      }
    )
  },
  text = "test-fitVARMxID-method-args"
)
