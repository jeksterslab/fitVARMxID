## ---- test-fitVARMxID-psi-fixed-false-sym-d-equal-false-null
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
    psi <- fitVARMxID:::.FitVARMxIDPsi(
      k = k,
      statenames = statenames,
      psi_diag = FALSE,
      psi_fixed = FALSE,
      psi_d_equal = FALSE,
      psi_d_values = NULL,
      psi_d_free = NULL,
      psi_d_lbound = NULL,
      psi_d_ubound = NULL,
      psi_l_values = NULL,
      psi_l_free = NULL,
      psi_l_lbound = NULL,
      psi_l_ubound = NULL
    )
    testthat::test_that(
      desc = paste(text, "list"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = is.list(
            x = psi
          )
        )
        testthat::expect_true(
          object = all(
            names(
              x = psi
            ) == c(
              "psi_l",
              "psi_l_vec",
              "psi_d",
              "psi_d_vec",
              "psi",
              "psi_vech",
              "psi_vec",
              "q_mat"
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "psi_l"),
      code = {
        testthat::skip_on_cran()
        obj <- psi$psi_l
        testthat::expect_true(
          object = class(
            x = obj
          ) == "SdiagMatrix"
        )
        testthat::expect_true(
          object = obj$name == "psi_l"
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
            c(
              obj$labels
            )[
              stats::complete.cases(
                c(
                  obj$labels
                )
              )
            ] == c(
              "psi_l_2_1",
              "psi_l_3_1",
              "psi_l_3_2"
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
      desc = paste(text, "psi_d"),
      code = {
        testthat::skip_on_cran()
        obj <- psi$psi_d
        testthat::expect_true(
          object = class(
            x = obj
          ) == "FullMatrix"
        )
        testthat::expect_true(
          object = obj$name == "psi_d"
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
              "psi",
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
      desc = paste(text, "psi"),
      code = {
        testthat::skip_on_cran()
        obj <- psi$psi
        testthat::expect_true(
          object = class(
            x = obj
          ) == "MxAlgebra"
        )
        testthat::expect_true(
          object = obj$name == "psi"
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
      desc = paste(text, "q_mat"),
      code = {
        testthat::skip_on_cran()
        obj <- psi$q_mat
        testthat::expect_true(
          object = class(
            x = obj
          ) == "MxAlgebra"
        )
        testthat::expect_true(
          object = obj$name == "Q"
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
  text = "test-fitVARMxID-psi-fixed-false-sym-d-equal-false-null"
)
