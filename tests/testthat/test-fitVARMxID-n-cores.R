## ---- test-fitVARMxID-n-cores
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::test_that(
      desc = paste(text, "NULL"),
      code = {
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDNCores(
            ncores = NULL,
            n = 10
          ),
          expected = 1L
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "at most n"),
      code = {
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDNCores(
            ncores = 2,
            n = 1
          ),
          expected = 1L
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "at least 1"),
      code = {
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDNCores(
            ncores = 0,
            n = 10
          ),
          expected = 1L
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "at most the allocated cores"),
      code = {
        # parallel::mcaffinity() does not exist on Windows
        available <- tryCatch(
          expr = length(x = parallel::mcaffinity()),
          error = function(e) {
            0L
          }
        )
        if (available < 1L) {
          available <- parallel::detectCores()
        }
        testthat::expect_lte(
          object = fitVARMxID:::.FitVARMxIDNCores(
            ncores = 1e6,
            n = 1e6
          ),
          expected = max(1L, available)
        )
      }
    )
  },
  text = "test-fitVARMxID-n-cores"
)
