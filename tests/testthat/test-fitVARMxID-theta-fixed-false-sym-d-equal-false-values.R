## ---- test-fitVARMxID-theta-fixed-false-sym-d-equal-false-values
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
      theta_diag = FALSE,
      theta_fixed = FALSE,
      theta_d_equal = FALSE,
      theta_d_values = rep(
        x = 1,
        times = k
      ),
      theta_d_free = NULL,
      theta_d_lbound = rep(
        x = -2.5,
        times = k
      ),
      theta_d_ubound = rep(
        x = 2.5,
        times = k
      ),
      theta_l_values = rep(
        x = 1,
        times = k * k
      ),
      theta_l_free = NULL,
      theta_l_lbound = rep(
        x = -2.5,
        times = k * k
      ),
      theta_l_ubound = rep(
        x = 2.5,
        times = k * k
      )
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
              "theta_l",
              "theta_l_vec",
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
      desc = paste(text, "theta_l"),
      code = {
        testthat::skip_on_cran()
        obj <- theta$theta_l
        testthat::expect_true(
          object = class(
            x = obj
          ) == "SdiagMatrix"
        )
        testthat::expect_true(
          object = obj$name == "theta_l"
        )
        testthat::expect_true(
          object = all(
            obj$values == matrix(
              data = c(
                0, 1, 1,
                0, 0, 1,
                0, 0, 0
              ),
              nrow = k,
              ncol = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            c(
              obj$labels
            )[
              stats::complete.cases(
                c(
                  obj$labels
                )
              )
            ] == c(
              "theta_l_2_1",
              "theta_l_3_1",
              "theta_l_3_2"
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$free == matrix(
              data = c(
                FALSE, TRUE, TRUE,
                FALSE, FALSE, TRUE,
                FALSE, FALSE, FALSE
              ),
              nrow = k,
              ncol = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            c(
              obj$lbound
            )[
              stats::complete.cases(
                c(
                  obj$lbound
                )
              )
            ] == -2.5
          )
        )
        testthat::expect_true(
          object = all(
            c(
              obj$ubound
            )[
              stats::complete.cases(
                c(
                  obj$ubound
                )
              )
            ] == 2.5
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
              data = 1,
              nrow = k,
              ncol = 1
            )
          )
        )
        testthat::expect_true(
          object = all(
            c(
              obj$labels
            ) == paste0(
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
            obj$lbound == -2.5
          )
        )
        testthat::expect_true(
          object = all(
            obj$ubound == 2.5
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "theta_vec"),
      code = {
        testthat::skip_on_cran()
        obj <- theta$theta_vec
        testthat::expect_true(
          object = class(
            x = obj
          ) == "FullMatrix"
        )
        testthat::expect_true(
          object = obj$name == "theta_vec"
        )
        testthat::expect_true(
          object = all(
            obj$values == matrix(
              data = 0,
              nrow = 0.5 * (k * (k + 1)),
              ncol = 1
            )
          )
        )
        testthat::expect_true(
          object = all(
            c(
              obj$labels
            ) == .Vech(
              x = outer(
                X = idx,
                Y = idx,
                FUN = function(x, y) {
                  paste0(
                    "theta[",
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
            obj$free == matrix(
              data = FALSE,
              nrow = 0.5 * (k * (k + 1)),
              ncol = 1
            )
          )
        )
        testthat::expect_true(
          object = all(
            is.na(x = obj$lbound)
          )
        )
        testthat::expect_true(
          object = all(
            is.na(x = obj$ubound)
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
  text = "test-fitVARMxID-theta-fixed-false-sym-d-equal-false-values"
)
