## ---- test-fitVARMxID-beta-fixed-false-values-ct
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
      beta_free = diag(
        x = TRUE,
        nrow = k,
        ncol = k
      ),
      beta_values = matrix(
        data = 1,
        nrow = k,
        ncol = k
      ),
      beta_lbound = matrix(
        data = -1,
        nrow = k,
        ncol = k
      ),
      beta_ubound = matrix(
        data = +1,
        nrow = k,
        ncol = k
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
        # the fixed elements as given, the free diagonal made stable
        testthat::expect_true(
          object = all(
            obj$values[!diag(x = TRUE, nrow = k, ncol = k)] == 1
          )
        )
        testthat::expect_lt(
          object = max(Re(z = eigen(x = obj$values)$values)),
          expected = 0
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
            ] == paste0(
              "beta",
              "_",
              idx,
              "_",
              idx
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$free == matrix(
              data = c(
                TRUE, FALSE, FALSE,
                FALSE, TRUE, FALSE,
                FALSE, FALSE, TRUE
              ),
              nrow = k,
              ncol = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            diag(
              x = obj$lbound
            ) == diag(
              x = matrix(
                data = c(
                  -1, NA, NA,
                  NA, -1, NA,
                  NA, NA, -1
                ),
                nrow = k,
                ncol = k
              )
            )
          )
        )
        testthat::expect_true(
          object = all(
            diag(
              x = obj$ubound
            ) == diag(
              x = matrix(
                data = c(
                  1, NA, NA,
                  NA, 1, NA,
                  NA, NA, 1
                ),
                nrow = k,
                ncol = k
              )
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
              times = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$labels == paste0(
              "beta",
              "[",
              idx,
              ",",
              idx,
              "]"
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
    beta <- fitVARMxID:::.FitVARMxIDBeta(
      k = k,
      statenames = statenames,
      beta_fixed = FALSE,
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
        # the fixed elements as given, the free diagonal made stable
        testthat::expect_true(
          object = all(
            obj$values[!diag(x = TRUE, nrow = k, ncol = k)] == 1
          )
        )
        testthat::expect_lt(
          object = max(Re(z = eigen(x = obj$values)$values)),
          expected = 0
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
            ] == paste0(
              "beta",
              "_",
              idx,
              "_",
              idx
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$free == matrix(
              data = c(
                TRUE, FALSE, FALSE,
                FALSE, TRUE, FALSE,
                FALSE, FALSE, TRUE
              ),
              nrow = k,
              ncol = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            diag(
              x = obj$lbound
            ) == diag(
              x = matrix(
                data = c(
                  -1, NA, NA,
                  NA, -1, NA,
                  NA, NA, -1
                ),
                nrow = k,
                ncol = k
              )
            )
          )
        )
        testthat::expect_true(
          object = all(
            diag(
              x = obj$ubound
            ) == diag(
              x = matrix(
                data = c(
                  1, NA, NA,
                  NA, 1, NA,
                  NA, NA, 1
                ),
                nrow = k,
                ncol = k
              )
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
              times = k
            )
          )
        )
        testthat::expect_true(
          object = all(
            obj$labels == paste0(
              "beta",
              "[",
              idx,
              ",",
              idx,
              "]"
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
  text = "test-fitVARMxID-beta-fixed-false-values-ct"
)
