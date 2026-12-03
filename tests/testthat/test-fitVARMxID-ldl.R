## ---- test-fitVARMxID-ldl
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(seed = 42)
    testthat::test_that(
      desc = paste(text, "LDL reconstructs the input matrix"),
      code = {
        a <- matrix(
          data = stats::rnorm(n = 16),
          nrow = 4,
          ncol = 4
        )
        x <- crossprod(x = a) + diag(x = 1e-6, nrow = 4)
        ldl <- LDL(x = x)
        inv_ldl <- InvLDL(s_l = ldl$s_l, uc_d = ldl$uc_d)
        testthat::expect_true(
          object = max(abs(x = x - inv_ldl)) < 1e-8
        )
        testthat::expect_true(
          object = all(
            .SymofVech(x = .Vech(x = x), k = 4) == x
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "LDL diagonal entries are positive"),
      code = {
        a <- matrix(data = stats::rnorm(n = 25), nrow = 5, ncol = 5)
        x <- crossprod(x = a) + diag(x = 1e-6, nrow = 5)
        out <- LDL(x = x)
        testthat::expect_true(
          object = all(out$d > 0)
        )
      }
    )
  },
  text = "test-fitVARMxID-ldl"
)
