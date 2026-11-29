## ---- test-fitVARMxID-fitvarmxid-start
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(42)
    if (!identical(Sys.getenv("NOT_CRAN"), "true") && !interactive()) {
      message("CRAN: tests skipped.")
      # nolint start
      return(invisible(NULL))
      # nolint end
    }
    k <- 2
    observed <- paste0("y", seq_len(k))
    beta <- 0.40 * diag(k)
    psi <- 0.10 * diag(k)
    mu <- c(1, 2)
    data <- as.data.frame(
      simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 100,
        mu0 = mu,
        sigma0_l = t(chol(simStateSpace::SSMCovEta(beta = beta, psi = psi))),
        alpha = c((diag(k) - beta) %*% mu),
        beta = beta,
        psi_l = t(chol(psi))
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
          seed = 42,
          silent = TRUE,
          ncores = 1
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
          FUN.VALUE = numeric(1)
        )
      }
    )
    testthat::test_that(
      paste(text, "same optimum"),
      {
        testthat::expect_true(
          all(fits[[1]]$converged) && all(fits[[2]]$converged)
        )
        testthat::expect_equal(
          m2ll[[1]],
          m2ll[[2]],
          tolerance = 1e-6
        )
        testthat::expect_equal(
          stats::coef(fits[[1]]),
          stats::coef(fits[[2]]),
          tolerance = 1e-3
        )
      }
    )
    testthat::test_that(
      paste(text, "fitting table"),
      {
        testthat::expect_identical(
          names(fits[[2]]$fitting),
          c("id", "step", "criterion", "boundary", "seconds")
        )
        testthat::expect_true(
          all(
            fits[[2]]$fitting$step %in%
              c("run", "tryhard", "rescue1", "rescue2")
          )
        )
        testthat::expect_true(
          all(fits[[1]]$fitting$step != "run")
        )
        testthat::expect_true(
          all(
            fits[[2]]$fitting$criterion %in%
              c("gradient", "newton")
          )
        )
        testthat::expect_false(
          any(fits[[2]]$fitting$boundary)
        )
      }
    )
  },
  text = "test-fitVARMxID-fitvarmxid-start"
)
