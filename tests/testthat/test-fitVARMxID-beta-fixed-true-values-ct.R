## ---- test-fitVARMxID-beta-fixed-true-values-ct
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
      beta_fixed = TRUE,
      beta_free = c(
        diag(
          x = TRUE,
          nrow = k,
          ncol = k
        )
      ),
      beta_values = c(
        matrix(
          data = 1,
          nrow = k,
          ncol = k
        )
      ),
      beta_lbound = c(
        matrix(
          data = -1,
          nrow = k,
          ncol = k
        )
      ),
      beta_ubound = c(
        matrix(
          data = +1,
          nrow = k,
          ncol = k
        )
      ),
      ct = TRUE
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
            obj$values == simStateSpace::ProjectToHurwitz(
              x = matrix(
                data = 1,
                nrow = k,
                ncol = k
              )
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
            obj$free == matrix(
              data = FALSE,
              nrow = k,
              ncol = k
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
  text = "test-fitVARMxID-beta-fixed-true-values-ct"
)
