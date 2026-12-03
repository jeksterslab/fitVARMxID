## ---- test-fitVARMxID-theta-fixed-false-diag-d-equal-false-null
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
    theta <- fitVARMxID:::.FitVARMxIDTheta(
      k = k,
      observed = observed,
      theta_diag = TRUE,
      theta_fixed = FALSE,
      theta_d_equal = FALSE,
      theta_d_values = NULL,
      theta_d_free = NULL,
      theta_d_lbound = NULL,
      theta_d_ubound = NULL,
      theta_l_values = NULL
    )
    testthat::test_that(
      desc = paste(text, "list"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = is.list(
            x = theta
          )
        )
        testthat::expect_true(
          object = all(
            names(
              x = theta
            ) == c(
              "theta_d",
              "theta_d_vec",
              "theta",
              "theta_vech",
              "theta_vec",
              "r_mat"
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "theta_d"),
      code = {
        testthat::skip_on_cran()
        obj <- theta$theta_d
        testthat::expect_true(
          object = class(
            x = obj
          ) == "FullMatrix"
        )
        testthat::expect_true(
          object = obj$name == "theta_d"
        )
        testthat::expect_true(
          object = all(
            obj$values == matrix(
              data = log(x = expm1(x = 1)),
              nrow = k,
              ncol = 1
            )
          )
        )
        testthat::expect_true(
          object = all(
            c(obj$labels) == paste0(
              "theta",
              "_",
              "d",
              "_",
              idx,
              "_",
              1
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$free == matrix(
              data = TRUE,
              nrow = k,
              ncol = 1
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$lbound == -30
          )
        )
        testthat::expect_true(
          object = all(
            obj$ubound == 650
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "theta"),
      code = {
        testthat::skip_on_cran()
        obj <- theta$theta
        testthat::expect_true(
          object = class(
            x = obj
          ) == "MxAlgebra"
        )
        testthat::expect_true(
          object = obj$name == "theta"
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
      desc = paste(text, "r_mat"),
      code = {
        testthat::skip_on_cran()
        obj <- theta$r_mat
        testthat::expect_true(
          object = class(
            x = obj
          ) == "MxAlgebra"
        )
        testthat::expect_true(
          object = obj$name == "R"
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
  text = "test-fitVARMxID-theta-fixed-false-diag-d-equal-false-null"
)
