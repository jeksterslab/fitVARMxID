## ---- test-fitVARMxID-n-cores
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::test_that(
      paste(text, "NULL"),
      {
        testthat::expect_identical(
          fitVARMxID:::.FitVARMxIDNCores(
            ncores = NULL,
            n = 10
          ),
          1L
        )
      }
    )
    testthat::test_that(
      paste(text, "at most n"),
      {
        testthat::expect_identical(
          fitVARMxID:::.FitVARMxIDNCores(
            ncores = 2,
            n = 1
          ),
          1L
        )
      }
    )
    testthat::test_that(
      paste(text, "at least 1"),
      {
        testthat::expect_identical(
          fitVARMxID:::.FitVARMxIDNCores(
            ncores = 0,
            n = 10
          ),
          1L
        )
      }
    )
    testthat::test_that(
      paste(text, "at most the allocated cores"),
      {
        # parallel::mcaffinity() does not exist on Windows
        available <- tryCatch(
          length(parallel::mcaffinity()),
          error = function(e) 0L
        )
        if (available < 1L) {
          available <- parallel::detectCores()
        }
        testthat::expect_lte(
          fitVARMxID:::.FitVARMxIDNCores(
            ncores = 1e6,
            n = 1e6
          ),
          max(1L, available)
        )
      }
    )
  },
  text = "test-fitVARMxID-n-cores"
)
