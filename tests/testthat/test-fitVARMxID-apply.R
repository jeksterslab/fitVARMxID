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
      desc = paste(text, "Hessian step size set and restored"),
      code = {
        Step <- function(...) {
          as.character(
            x = OpenMx::mxOption(key = "Gradient step size")
          )
        }
        Fail <- function(...) {
          stop("failed")
        }
        default <- Step()
        on.exit(
          expr = fitVARMxID:::.FitVARMxIDHessianStep(
            value = default
          ),
          add = TRUE
        )
        Check <- function(ncores) {
          before <- Step()
          out <- fitVARMxID:::.FitVARMxIDApply(
            x = list(a = 1, b = 2),
            fun = Step,
            ncores = ncores
          )
          for (j in out) {
            testthat::expect_identical(
              object = as.numeric(x = j),
              expected = 1e-5
            )
          }
          testthat::expect_identical(object = Step(), expected = before)
          if (ncores == 1L) {
            testthat::expect_error(
              object = fitVARMxID:::.FitVARMxIDApply(
                x = list(a = 1),
                fun = Fail,
                ncores = ncores
              ),
              regexp = "failed"
            )
            testthat::expect_identical(object = Step(), expected = before)
          }
        }
        Check(ncores = 1L)
        # the user's own value
        fitVARMxID:::.FitVARMxIDHessianStep(value = 1e-4)
        Check(ncores = 1L)
        testthat::skip_on_cran()
        Check(ncores = 2L)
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
