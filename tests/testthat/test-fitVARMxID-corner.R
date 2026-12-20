## ---- test-fitVARMxID-corner
# error = "full": the LDL parameterization of `error` has a corner.
# When the first variance reaches zero, its covariances have no effect
# and the optimizer stops, also when the best solution is elsewhere.
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    Corner <- function(d,
                       l_free = TRUE) {
      # a model with the matrices that .FitVARMxIDCorner() reads
      k <- length(x = d)
      set.seed(seed = 42)
      y <- as.data.frame(
        x = matrix(data = stats::rnorm(n = 20 * k), ncol = k)
      )
      names(x = y) <- paste0("y", seq_len(length.out = k))
      low <- lower.tri(x = diag(x = k))
      index <- outer(
        X = seq_len(length.out = k),
        Y = seq_len(length.out = k),
        FUN = function(i, j) {
          paste0("theta_l_", i, "_", j)
        }
      )
      index[!low] <- NA
      fitVARMxID:::.FitVARMxIDCorner(
        fit = OpenMx::mxModel(
          model = "corner",
          OpenMx::mxData(observed = y, type = "raw"),
          OpenMx::mxMatrix(
            type = "Full",
            nrow = k,
            ncol = 1,
            free = TRUE,
            values = d,
            labels = paste0("theta_d_", seq_len(length.out = k), "_1"),
            name = "theta_d"
          ),
          OpenMx::mxMatrix(
            type = "Full",
            nrow = k,
            ncol = k,
            free = low & l_free,
            values = 0.3 * low,
            labels = index,
            name = "theta_l"
          )
        ),
        observed = names(x = y)
      )
    }
    testthat::test_that(
      paste(text, "which variances"),
      {
        # the last variance has no covariance below it
        testthat::expect_null(object = Corner(d = c(1, 1, 1)))
        testthat::expect_null(object = Corner(d = c(1, 1, -20)))
        testthat::expect_null(
          object = Corner(d = c(-20, 1, 1), l_free = FALSE)
        )
        x <- Corner(d = c(1, -20, 1))
        testthat::expect_identical(
          object = x$theta_d$values[c(1, 3), 1],
          expected = c(1, 1)
        )
        testthat::expect_equal(
          object = fitVARMxID::Softplus(x = x$theta_d$values[2, 1]),
          expected = 0.1 * stats::var(x = x$data$observed$y2)
        )
        testthat::expect_identical(
          object = x$theta_l$values[lower.tri(x = diag(x = 3))],
          expected = c(0.3, 0.3, 0)
        )
      }
    )
    testthat::test_that(
      paste(text, "near singular"),
      {
        testthat::skip_on_cran()
        # replications 243 and 3 of the condition dt-error-full in .sim/
        Fit <- function(seed) {
          beta <- matrix(data = c(0.6, 0.2, -0.1, 0.5), nrow = 2)
          psi <- matrix(data = c(1, 0.3, 0.3, 1), nrow = 2)
          sigma0 <- simStateSpace::SSMCovEta(beta = beta, psi = psi)
          set.seed(seed = seed)
          sim <- simStateSpace::SimSSMFixed(
            n = 1,
            time = 1000,
            delta_t = 1,
            mu0 = c(1, 2),
            sigma0_l = t(x = chol(x = sigma0)),
            alpha = c((diag(x = 2) - beta) %*% c(1, 2)),
            beta = beta,
            psi_l = t(x = chol(x = psi)),
            nu = c(0, 0),
            lambda = diag(x = 2),
            theta_l = t(
              x = chol(x = matrix(data = c(0.3, 0.1, 0.1, 0.3), nrow = 2))
            ),
            type = 0
          )
          fitVARMxID::FitVARMxID(
            data = as.data.frame(x = sim),
            observed = c("y1", "y2"),
            id = "id",
            error = "full",
            control = fitVARMxID::FitVARMxIDControl(
              seed = seed,
              silent = TRUE,
              ncores = 1
            )
          )
        }
        # it stopped at 6207.49 with a zero variance; the lowest value
        # found by optim() with a Kalman filter in base R is 6204.09
        fit <- suppressWarnings(expr = Fit(seed = 6243))
        testthat::expect_true(object = all(fit$converged))
        testthat::expect_lt(
          object = fit$diagnostics$minus2ll,
          expected = 6204.1
        )
        testthat::expect_gt(
          object = stats::coef(object = fit)[[1]][["theta[1,1]"]],
          expected = 0.05
        )
        # an eigenvalue of 8e-8, which had no warning
        testthat::expect_warning(
          object = fit <- Fit(seed = 6003),
          regexp = "near zero"
        )
        testthat::expect_identical(
          object = fit$diagnostics$var_near_zero,
          expected = "theta (near singular)"
        )
      }
    )
  },
  text = "test-fitVARMxID-corner"
)
