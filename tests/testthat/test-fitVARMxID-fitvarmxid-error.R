## ---- test-fitVARMxID-fitvarmxid-error
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::skip_on_cran()
    set.seed(seed = 42)
    if (identical(x = Sys.getenv(x = "GITHUB_TEST"), y = "true")) {
      ci <- TRUE
      n <- 5
      time <- 1000
      tol <- 0.20
    } else {
      ci <- FALSE
      n <- 2
      time <- 100
      tol <- 1.00
    }
    k <- 2
    alpha <- rep(x = 0, times = k)
    beta <- 0.50 * diag(x = k)
    mu <- c(solve(a = diag(x = k) - beta) %*% alpha)
    psi <- 0.10 * diag(x = k)
    psi_l <- t(x = chol(x = psi))
    mu0 <- simStateSpace::SSMMeanEta(
      beta = beta,
      alpha = alpha
    )
    sigma0 <- simStateSpace::SSMCovEta(
      beta = beta,
      psi = psi
    )
    sigma0 <- 0.5 * (sigma0 + t(x = sigma0))
    sigma0_l <- t(x = chol(x = sigma0))
    nu <- rep(x = 0, times = k)
    lambda <- diag(x = k)
    theta <- matrix(data = 0, nrow = k, ncol = k)
    sim <- simStateSpace::SimSSMVARFixed(
      n = n,
      time = time,
      mu0 = mu0,
      sigma0_l = sigma0_l,
      alpha = alpha,
      beta = beta,
      psi_l = psi_l
    )
    data <- as.data.frame(x = sim)
    testthat::test_that(
      desc = paste(text, "setpoint and obs_intercept"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_error(
          object = FitVARMxID(
            data = data,
            observed = paste0("y", seq_len(length.out = k)),
            id = "id",
            center = TRUE,
            free = list(setpoint = TRUE, obs_intercept = TRUE)
          ),
          regexp = "`setpoint` and `obs_intercept`"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "intercept and obs_intercept"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_error(
          object = FitVARMxID(
            data = data,
            observed = paste0("y", seq_len(length.out = k)),
            id = "id",
            center = FALSE,
            free = list(intercept = TRUE, obs_intercept = TRUE)
          ),
          regexp = "`intercept` and `obs_intercept`"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "ct without time"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_error(
          object = FitVARMxID(
            data = data,
            observed = paste0("y", seq_len(length.out = k)),
            id = "id",
            ct = TRUE
          ),
          regexp = "`time` cannot be `NULL`"
        )
      }
    )
  },
  text = "test-fitVARMxID-fitvarmxid-error"
)
