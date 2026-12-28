## ---- test-fitVARMxID-call
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::test_that(
      desc = paste(text, "NULL when the pass fails"),
      code = {
        model <- OpenMx::mxModel(model = "input")
        Call <- function(what) {
          fitVARMxID:::.FitVARMxIDCall(
            x = model,
            what = what,
            seed = NULL
          )
        }
        testthat::expect_null(
          object = Call(
            what = function(x) {
              stop("fail")
            }
          )
        )
        # mxTryHard() returns a "try-error" when every try fails
        testthat::expect_null(
          object = Call(
            what = function(x) {
              try(expr = stop("fail"), silent = TRUE)
            }
          )
        )
        testthat::expect_identical(
          object = Call(what = identity),
          expected = model
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "same seed, same draw"),
      code = {
        draws <- numeric(length = 0)
        for (i in 1:2) {
          fitVARMxID:::.FitVARMxIDCall(
            x = i,
            what = function(x) {
              draws[x] <<- stats::rnorm(n = 1)
            },
            seed = 42
          )
        }
        testthat::expect_length(object = draws, n = 2)
        testthat::expect_identical(
          object = draws[1],
          expected = draws[2]
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "seed reset"),
      code = {
        set.seed(seed = 1)
        seed_old <- .Random.seed
        fitVARMxID:::.FitVARMxIDCall(
          x = 1,
          what = function(x) {
            stats::rnorm(n = 1)
          },
          seed = 42
        )
        fitVARMxID:::.FitVARMxIDSeedReset(
          seed_old = seed_old
        )
        testthat::expect_identical(
          object = .Random.seed,
          expected = seed_old
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "not a model"),
      code = {
        testthat::expect_true(
          object = fitVARMxID:::.MxHelperNeedsRescue(
            model = "Error in mxRun"
          )
        )
        testthat::expect_null(
          object = fitVARMxID:::.RobustSE(
            model = "Error in mxRun"
          )
        )
      }
    )
  },
  text = "test-fitVARMxID-call"
)
