## ---- test-fitVARMxID-blocks
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    k <- 2
    Blocks <- function(center = TRUE,
                       noise = "full",
                       error = "none",
                       initial = "stationary",
                       free = list(),
                       values = list(),
                       lbound = list(),
                       ubound = list(),
                       equal = list()) {
      fitVARMxID:::.FitVARMxIDBlocks(
        k = k,
        center = center,
        noise = noise,
        error = error,
        initial = initial,
        free = free,
        values = values,
        lbound = lbound,
        ubound = ubound,
        equal = equal
      )
    }
    testthat::test_that(
      desc = paste(text, "defaults"),
      code = {
        out <- Blocks()
        testthat::expect_false(object = out$mu_fixed)
        testthat::expect_false(object = out$beta_fixed)
        testthat::expect_false(object = out$psi_fixed)
        testthat::expect_false(object = out$psi_diag)
        testthat::expect_true(object = out$theta_fixed)
        testthat::expect_true(object = out$mu0_func)
        # the initial condition has no other internal arguments
        testthat::expect_identical(
          object = grep(
            pattern = "^(mu0|sigma0)_",
            x = names(x = out),
            value = TRUE
          ),
          expected = c(
            "mu0_func", "mu0_values", "sigma0_func",
            "sigma0_d_values", "sigma0_l_values"
          )
        )
        testthat::expect_true(object = out$sigma0_func)
      }
    )
    testthat::test_that(
      desc = paste(text, "covariance values round trip (LDL)"),
      code = {
        psi <- matrix(data = c(0.20, 0.05, 0.05, 0.10), nrow = k)
        out <- Blocks(
          free = list(noise = FALSE),
          values = list(noise = psi)
        )
        testthat::expect_true(object = out$psi_fixed)
        d <- log1p(x = exp(x = out$psi_d_values))
        l <- diag(x = k)
        l[lower.tri(x = l)] <- out$psi_l_values[lower.tri(x = l)]
        testthat::expect_equal(
          object = l %*% diag(x = c(d)) %*% t(x = l),
          expected = psi,
          tolerance = 1e-10
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "structure arguments"),
      code = {
        testthat::expect_true(object = Blocks(noise = "diag")$psi_diag)
        out <- Blocks(error = "diag")
        testthat::expect_false(object = out$theta_fixed)
        testthat::expect_true(object = out$theta_diag)
        out <- Blocks(error = "full")
        testthat::expect_false(object = out$theta_diag)
        out <- Blocks(
          center = FALSE,
          free = list(intercept = FALSE),
          values = list(intercept = c(1, 2))
        )
        testthat::expect_true(object = out$alpha_fixed)
        testthat::expect_equal(object = c(out$alpha_values), expected = c(1, 2))
      }
    )
    testthat::test_that(
      desc = paste(text, "errors"),
      code = {
        testthat::expect_error(
          object = Blocks(free = list(effect = TRUE)),
          regexp = "Unknown block"
        )
        testthat::expect_error(
          object = Blocks(free = list(intercept = TRUE)),
          regexp = "the mean block is `setpoint`"
        )
        testthat::expect_error(
          object = Blocks(values = list(error = diag(x = k))),
          regexp = "error = \"none\""
        )
        testthat::expect_error(
          object = Blocks(equal = list(effects = TRUE)),
          regexp = "covariance blocks only"
        )
        testthat::expect_error(
          object = Blocks(
            values = list(noise = matrix(data = c(1, 2, 2, 1), nrow = k))
          ),
          regexp = "positive definite"
        )
        testthat::expect_error(
          object = Blocks(
            lbound = list(noise = matrix(data = 0, nrow = k, ncol = k))
          ),
          regexp = "bounds the variances only"
        )
        testthat::expect_error(
          object = Blocks(
            free = list(noise = matrix(data = TRUE, nrow = 3, ncol = 3))
          ),
          regexp = "symmetric logical matrix"
        )
      }
    )
  },
  text = "test-fitVARMxID-blocks"
)
