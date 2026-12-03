## ---- test-fitVARMxID-beta-fixed-true-null-ct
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
      beta_free = NULL,
      beta_values = NULL,
      beta_lbound = NULL,
      beta_ubound = NULL,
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
            obj$values == matrix(
              data = 0,
              nrow = k,
              ncol = k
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


    beta_name <- beta$beta@name
    beta_values <- beta$beta@values
    beta_labels <- beta$beta@labels
    beta_free <- beta$beta@free
    beta_lbound <- beta$beta@lbound
    beta_ubound <- beta$beta@ubound
    testthat::test_that(
      desc = paste(text, "class"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = class(x = beta$beta) == "FullMatrix"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "name"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = beta_name == "beta"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "values"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            beta_values == diag(
              x = 0,
              nrow = k,
              ncol = k
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "labels"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            is.na(x = beta_labels)
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "free"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(!beta_free)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "lbound"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            is.na(x = beta_lbound)
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "ubound"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            is.na(x = beta_ubound)
          )
        )
      }
    )
  },
  text = "test-fitVARMxID-beta-fixed-true-null-ct"
)
