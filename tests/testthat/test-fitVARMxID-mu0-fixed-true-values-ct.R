## ---- test-fitVARMxID-mu0-fixed-true-values-ct
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::skip_on_cran()
    k <- 3
    idx <- seq_len(length.out = k)
    statenames <- paste0(
      "eta",
      idx
    )
    mu0 <- fitVARMxID:::.FitVARMxIDMu0(
      k = k,
      statenames = statenames,
      mu0_fixed = TRUE,
      mu0_func = FALSE,
      mu0_free = NULL,
      mu0_values = rep(
        x = 1,
        times = k
      ),
      mu0_lbound = NULL,
      mu0_ubound = NULL,
      ct = TRUE
    )
    testthat::test_that(
      desc = paste(text, "list"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = is.list(
            x = mu0
          )
        )
        testthat::expect_true(
          object = all(
            names(
              x = mu0
            ) == c(
              "mu0",
              "x0_mat"
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "mu0"),
      code = {
        testthat::skip_on_cran()
        obj <- mu0$mu0
        testthat::expect_true(
          object = class(
            x = obj
          ) == "FullMatrix"
        )
        testthat::expect_true(
          object = obj$name == "mu0"
        )
        testthat::expect_true(
          object = all(
            obj$values == rep(
              x = 1,
              times = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            is.na(
              x = obj$labels
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$free == rep(
              x = FALSE,
              times = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            is.na(
              x = obj$lbound
            )
          )
        )
        testthat::expect_true(
          object = all(
            is.na(
              x = obj$ubound
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "x0_mat"),
      code = {
        testthat::skip_on_cran()
        obj <- mu0$x0_mat
        testthat::expect_true(
          object = class(
            x = obj
          ) == "MxAlgebra"
        )
        testthat::expect_true(
          object = obj$name == "x0"
        )
        testthat::expect_true(
          object = is.null(
            x = obj$values
          )
        )
        testthat::expect_true(
          object = is.null(
            x = obj$labels
          )
        )
        testthat::expect_true(
          object = is.null(
            x = obj$free
          )
        )
        testthat::expect_true(
          object = is.null(
            x = obj$lbound
          )
        )
        testthat::expect_true(
          object = is.null(
            x = obj$ubound
          )
        )
      }
    )
  },
  text = "test-fitVARMxID-mu0-fixed-true-values-ct"
)
