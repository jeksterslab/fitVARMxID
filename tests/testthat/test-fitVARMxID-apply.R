## ---- test-fitVARMxID-apply
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    x <- list(
      a = 1,
      b = 2,
      c = 3
    )
    fun <- function(x,
                    y) {
      x + y
    }
    testthat::test_that(
      desc = paste(text, "serial"),
      code = {
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDApply(
            x = x,
            fun = fun,
            ncores = 1L,
            y = 10
          ),
          expected = list(
            a = 11,
            b = 12,
            c = 13
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "unnamed input"),
      code = {
        testthat::expect_null(
          object = names(
            x = fitVARMxID:::.FitVARMxIDApply(
              x = 1:3,
              fun = fun,
              ncores = 1L,
              y = 10
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "two cores give the serial result"),
      code = {
        testthat::skip_on_os(os = "windows")
        threads <- OpenMx::mxOption(
          key = "Number of Threads"
        )
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDApply(
            x = x,
            fun = fun,
            ncores = 2L,
            y = 10
          ),
          expected = fitVARMxID:::.FitVARMxIDApply(
            x = x,
            fun = fun,
            ncores = 1L,
            y = 10
          )
        )
        testthat::expect_identical(
          object = OpenMx::mxOption(
            key = "Number of Threads"
          ),
          expected = threads
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "control"),
      code = {
        control <- fitVARMxID:::.FitVARMxIDControl()
        testthat::expect_length(
          object = control,
          n = 19L
        )
        testthat::expect_identical(
          object = control$nd_tol,
          expected = 1e-4
        )
        testthat::expect_true(
          object = "relax_exclude" %in% names(x = control)
        )
        testthat::expect_null(
          object = control$relax_exclude
        )
      }
    )
  },
  text = "test-fitVARMxID-apply"
)
