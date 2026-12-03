## ---- test-fitVARMxID-nu-fixed-false-values
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::skip_on_cran()
    k <- 3
    idx <- seq_len(length.out = k)
    observed <- paste0(
      "y",
      idx
    )
    nu <- fitVARMxID:::.FitVARMxIDNu(
      k = k,
      observed = observed,
      nu_fixed = FALSE,
      nu_free = rep(
        x = TRUE,
        times = k
      ),
      nu_values = rep(
        x = 1,
        times = k
      ),
      nu_lbound = rep(
        x = -1,
        times = k
      ),
      nu_ubound = rep(
        x = +1,
        times = k
      )
    )
    testthat::test_that(
      desc = paste(text, "list"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = is.list(
            x = nu
          )
        )
        testthat::expect_true(
          object = all(
            names(
              x = nu
            ) == c(
              "nu",
              "nu_vec",
              "d_mat"
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "nu"),
      code = {
        testthat::skip_on_cran()
        obj <- nu$nu
        testthat::expect_true(
          object = class(
            x = obj
          ) == "FullMatrix"
        )
        testthat::expect_true(
          object = obj$name == "nu"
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
              "nu_",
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
      desc = paste(text, "nu_vec"),
      code = {
        testthat::skip_on_cran()
        obj <- nu$nu_vec
        testthat::expect_true(
          object = class(
            x = obj
          ) == "FullMatrix"
        )
        testthat::expect_true(
          object = obj$name == "nu_vec"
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
              "nu[",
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
      desc = paste(text, "d_mat"),
      code = {
        testthat::skip_on_cran()
        obj <- nu$d_mat
        testthat::expect_true(
          object = class(
            x = obj
          ) == "MxAlgebra"
        )
        testthat::expect_true(
          object = obj$name == "D"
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
  text = "test-fitVARMxID-nu-fixed-false-values"
)
