## ---- test-fitVARMxID-align
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    testthat::test_that(
      desc = paste(text, "vectors and matrices"),
      code = {
        x <- list(
          a = c(p = 1, q = 2),
          c = c(p = 3, q = 4)
        )
        out <- fitVARMxID:::.FitVARMxIDAlign(
          x = x,
          ids = c("a", "b", "c")
        )
        testthat::expect_identical(
          object = names(x = out),
          expected = c("a", "b", "c")
        )
        testthat::expect_identical(object = out$a, expected = x$a)
        testthat::expect_identical(
          object = out$b,
          expected = c(p = NA_real_, q = NA_real_)
        )
        m <- list(a = diag(x = 2))
        out <- fitVARMxID:::.FitVARMxIDAlign(
          x = m,
          ids = c("z", "a")
        )
        testthat::expect_identical(
          object = dim(x = out$z),
          expected = c(2L, 2L)
        )
        testthat::expect_true(object = all(is.na(x = out$z)))
        testthat::expect_identical(
          object = names(x = out),
          expected = c("z", "a")
        )
      }
    )
  },
  text = "test-fitVARMxID-align"
)
