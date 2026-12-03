## ---- test-fitVARMxID-beta-fixed-false-null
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
    beta <- fitVARMxID:::.FitVARMxIDBeta(
      k = k,
      statenames = statenames,
      beta_fixed = FALSE,
      beta_free = NULL,
      beta_values = NULL,
      beta_lbound = NULL,
      beta_ubound = NULL,
      ct = FALSE
    )
    testthat::test_that(
      desc = paste(text, "list"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = is.list(
            x = beta
          )
        )
        testthat::expect_true(
          object = all(
            names(
              x = beta
            ) == c(
              "beta",
              "beta_vec",
              "a_mat"
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "beta"),
      code = {
        testthat::skip_on_cran()
        obj <- beta$beta
        testthat::expect_true(
          object = class(
            x = obj
          ) == "FullMatrix"
        )
        testthat::expect_true(
          object = obj$name == "beta"
        )
        testthat::expect_true(
          object = all(
            obj$values == 0.001 * diag(x = k)
          )
        )
        testthat::expect_true(
          object = all(
            obj$labels == outer(
              X = idx,
              Y = idx,
              FUN = function(x, y) {
                paste0(
                  "beta",
                  "_",
                  x,
                  "_",
                  y
                )
              }
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$free == matrix(
              data = TRUE,
              nrow = k,
              ncol = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$lbound == matrix(
              data = -2.5,
              nrow = k,
              ncol = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$ubound == matrix(
              data = 2.5,
              nrow = k,
              ncol = k
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "beta_vec"),
      code = {
        testthat::skip_on_cran()
        obj <- beta$beta_vec
        testthat::expect_true(
          object = class(
            x = obj
          ) == "FullMatrix"
        )
        testthat::expect_true(
          object = obj$name == "beta_vec"
        )
        testthat::expect_true(
          object = all(
            obj$values == rep(
              x = 0,
              times = k * k
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$labels == c(
              outer(
                X = idx,
                Y = idx,
                FUN = function(x, y) {
                  paste0(
                    "beta",
                    "[",
                    x,
                    ",",
                    y,
                    "]"
                  )
                }
              )
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$free == rep(
              x = FALSE,
              times = k * k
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
      desc = paste(text, "a_mat"),
      code = {
        testthat::skip_on_cran()
        obj <- beta$a_mat
        testthat::expect_true(
          object = class(
            x = obj
          ) == "MxAlgebra"
        )
        testthat::expect_true(
          object = obj$name == "A"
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
  text = "test-fitVARMxID-beta-fixed-false-null"
)
