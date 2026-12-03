## ---- test-fitVARMxID-fitvarmxid-start
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(seed = 42)
    testthat::skip_on_cran()
    k <- 2
    observed <- paste0("y", seq_len(length.out = k))
    beta <- 0.40 * diag(x = k)
    psi <- 0.10 * diag(x = k)
    mu <- c(1, 2)
    data <- as.data.frame(
      x = simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 100,
        mu0 = mu,
        sigma0_l = t(
          x = chol(x = simStateSpace::SSMCovEta(beta = beta, psi = psi))
        ),
        alpha = c((diag(x = k) - beta) %*% mu),
        beta = beta,
        psi_l = t(x = chol(x = psi))
      )
    )
    fits <- lapply(
      X = c("default", "data"),
      FUN = function(start) {
        fitVARMxID::FitVARMxID(
          data = data,
          observed = observed,
          id = "id",
          center = TRUE,
          start = start,
          control = FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1)
        )
      }
    )
    m2ll <- lapply(
      X = fits,
      FUN = function(fit) {
        vapply(
          X = fit$output,
          FUN = function(x) {
            x$output$minimum
          },
          FUN.VALUE = numeric(length = 1)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "same optimum"),
      code = {
        testthat::expect_true(
          object = all(fits[[1]]$converged) && all(fits[[2]]$converged)
        )
        testthat::expect_equal(
          object = m2ll[[1]],
          expected = m2ll[[2]],
          tolerance = 1e-6
        )
        testthat::expect_equal(
          object = stats::coef(object = fits[[1]]),
          expected = stats::coef(object = fits[[2]]),
          tolerance = 1e-3
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "fitting table"),
      code = {
        testthat::expect_identical(
          object = names(x = fits[[2]]$fitting),
          expected = c("id", "step", "criterion", "boundary", "seconds")
        )
        testthat::expect_true(
          object = all(
            fits[[2]]$fitting$step %in%
              c("run", "tryhard", "rescue1", "rescue2")
          )
        )
        testthat::expect_true(
          object = all(fits[[1]]$fitting$step != "run")
        )
        testthat::expect_true(
          object = all(
            fits[[2]]$fitting$criterion %in%
              c("gradient", "newton")
          )
        )
        testthat::expect_false(
          object = any(fits[[2]]$fitting$boundary)
        )
      }
    )
  },
  text = "test-fitVARMxID-fitvarmxid-start"
)
