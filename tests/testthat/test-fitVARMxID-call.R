## ---- test-fitVARMxID-call
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::test_that(
      paste(text, "error keeps the input"),
      {
        testthat::expect_identical(
          fitVARMxID:::.FitVARMxIDCall(
            x = "input",
            what = function(x) {
              stop("fail")
            },
            seed = NULL
          ),
          "input"
        )
      }
    )
    testthat::test_that(
      paste(text, "same seed, same draw"),
      {
        draw <- function(x) {
          stats::rnorm(1)
        }
        testthat::expect_identical(
          fitVARMxID:::.FitVARMxIDCall(
            x = 1,
            what = draw,
            seed = 42
          ),
          fitVARMxID:::.FitVARMxIDCall(
            x = 2,
            what = draw,
            seed = 42
          )
        )
      }
    )
    testthat::test_that(
      paste(text, "seed reset"),
      {
        set.seed(1)
        seed_old <- .Random.seed
        fitVARMxID:::.FitVARMxIDCall(
          x = 1,
          what = function(x) {
            stats::rnorm(1)
          },
          seed = 42
        )
        fitVARMxID:::.FitVARMxIDSeedReset(
          seed_old = seed_old
        )
        testthat::expect_identical(
          .Random.seed,
          seed_old
        )
      }
    )
    testthat::test_that(
      paste(text, "not a model"),
      {
        testthat::expect_true(
          fitVARMxID:::.MxHelperNeedsRescue(
            model = "Error in mxRun"
          )
        )
        testthat::expect_null(
          fitVARMxID:::.RobustSE(
            model = "Error in mxRun"
          )
        )
      }
    )
  },
  text = "test-fitVARMxID-call"
)
