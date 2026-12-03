## ---- test-fitVARMxID-call
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::test_that(
      desc = paste(text, "error keeps the input"),
      code = {
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDCall(
            x = "input",
            what = function(x) {
              stop("fail")
            },
            seed = NULL
          ),
          expected = "input"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "same seed, same draw"),
      code = {
        draw <- function(x) {
          stats::rnorm(n = 1)
        }
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDCall(
            x = 1,
            what = draw,
            seed = 42
          ),
          expected = fitVARMxID:::.FitVARMxIDCall(
            x = 2,
            what = draw,
            seed = 42
          )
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
