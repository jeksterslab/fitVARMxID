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
      paste(text, "serial"),
      {
        testthat::expect_identical(
          fitVARMxID:::.FitVARMxIDApply(
            x = x,
            fun = fun,
            ncores = 1L,
            y = 10
          ),
          list(
            a = 11,
            b = 12,
            c = 13
          )
        )
      }
    )
    testthat::test_that(
      paste(text, "unnamed input"),
      {
        testthat::expect_null(
          names(
            fitVARMxID:::.FitVARMxIDApply(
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
      paste(text, "two cores give the serial result"),
      {
        testthat::skip_on_os("windows")
        threads <- OpenMx::mxOption(
          key = "Number of Threads"
        )
        testthat::expect_identical(
          fitVARMxID:::.FitVARMxIDApply(
            x = x,
            fun = fun,
            ncores = 2L,
            y = 10
          ),
          fitVARMxID:::.FitVARMxIDApply(
            x = x,
            fun = fun,
            ncores = 1L,
            y = 10
          )
        )
        testthat::expect_identical(
          OpenMx::mxOption(
            key = "Number of Threads"
          ),
          threads
        )
      }
    )
    testthat::test_that(
      paste(text, "control"),
      {
        control <- fitVARMxID:::.FitVARMxIDControl()
        testthat::expect_length(
          control,
          19L
        )
        testthat::expect_identical(
          control$nd_tol,
          1e-4
        )
        testthat::expect_true(
          "relax_exclude" %in% names(control)
        )
        testthat::expect_null(
          control$relax_exclude
        )
      }
    )
  },
  text = "test-fitVARMxID-apply"
)
