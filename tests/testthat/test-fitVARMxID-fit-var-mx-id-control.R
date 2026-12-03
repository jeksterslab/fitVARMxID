## ---- test-fitVARMxID-fit-var-mx-id-control
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    testthat::test_that(
      desc = paste(text, "defaults"),
      code = {
        out <- FitVARMxIDControl()
        testthat::expect_type(object = out, type = "list")
        testthat::expect_null(object = out$seed)
        testthat::expect_null(object = out$ncores)
        testthat::expect_false(object = out$silent)
        testthat::expect_true(object = out$rescue)
      }
    )
    testthat::test_that(
      desc = paste(text, "values"),
      code = {
        out <- FitVARMxIDControl(
          seed = 42,
          tries_explore = 5,
          tries_local = 5,
          max_attempts = 2,
          silent = TRUE,
          ncores = 1
        )
        testthat::expect_identical(object = out$seed, expected = 42)
        testthat::expect_identical(object = out$tries_explore, expected = 5)
        testthat::expect_identical(object = out$ncores, expected = 1)
      }
    )
    testthat::test_that(
      desc = paste(text, "errors"),
      code = {
        testthat::expect_error(object = FitVARMxIDControl(tries_explore = -1))
        testthat::expect_error(object = FitVARMxIDControl(silent = "yes"))
        testthat::expect_error(object = FitVARMxIDControl(ncores = 0))
      }
    )
  },
  text = "test-fitVARMxID-fit-var-mx-id-control"
)
