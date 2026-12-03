## ---- test-fitVARMxID-mu-fixed-false-values-ct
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
    mu <- fitVARMxID:::.FitVARMxIDMu(
      k = k,
      statenames = statenames,
      mu_fixed = FALSE,
      mu_free = matrix(
        data = rep(
          x = TRUE,
          times = k
        ),
        nrow = k
      ),
      mu_values = matrix(
        data = rep(
          x = 1,
          times = k
        ),
        nrow = k
      ),
      mu_lbound = matrix(
        data = rep(
          x = -1,
          times = k
        ),
        nrow = k
      ),
      mu_ubound = matrix(
        data = rep(
          x = +1,
          times = k
        ),
        nrow = k
      ),
      ct = TRUE
    )
    testthat::test_that(
      desc = paste(text, "list"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = is.list(x = mu)
        )
        testthat::expect_true(
          object = all(
            names(x = mu) == c(
              "alpha",
              "mu",
              "mu_vec",
              "b_mat"
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "mu"),
      code = {
        testthat::skip_on_cran()
        obj <- mu$mu
        testthat::expect_true(
          object = class(
            x = obj
          ) == "FullMatrix"
        )
        testthat::expect_true(
          object = obj$name == "mu"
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
            obj$labels == paste0(
              "mu_",
              seq_len(length.out = k),
              "_1"
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$free == rep(
              x = TRUE,
              times = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$lbound == rep(
              x = -1,
              times = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$ubound == rep(
              x = 1,
              times = k
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "mu_vec"),
      code = {
        testthat::skip_on_cran()
        obj <- mu$mu_vec
        testthat::expect_true(
          object = class(
            x = obj
          ) == "FullMatrix"
        )
        testthat::expect_true(
          object = obj$name == "mu_vec"
        )
        testthat::expect_true(
          object = all(
            obj$values == rep(
              x = 0,
              times = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$labels == paste0(
              "mu[",
              seq_len(length.out = k),
              ",",
              "1]"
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
      desc = paste(text, "alpha"),
      code = {
        testthat::skip_on_cran()
        obj <- mu$alpha
        testthat::expect_true(
          object = class(
            x = obj
          ) == "MxAlgebra"
        )
        testthat::expect_true(
          object = obj$name == "alpha"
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
    testthat::test_that(
      desc = paste(text, "b_mat"),
      code = {
        testthat::skip_on_cran()
        obj <- mu$b_mat
        testthat::expect_true(
          object = class(
            x = obj
          ) == "MxAlgebra"
        )
        testthat::expect_true(
          object = obj$name == "B"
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
  text = "test-fitVARMxID-mu-fixed-false-values-ct"
)
