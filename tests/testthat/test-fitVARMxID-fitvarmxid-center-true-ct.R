## ---- test-fitVARMxID-fitvarmxid-center-true-ct
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(seed = 42)
    testthat::skip_on_cran()
    if (identical(x = Sys.getenv(x = "GITHUB_TEST"), y = "true")) {
      ci <- TRUE
      n <- 5
      time <- 1000
      tol <- 0.20
    } else {
      ci <- FALSE
      n <- 2
      time <- 200
      tol <- 0.20
    }
    k <- 2
    mu <- rep(x = 0, times = k)
    # not symmetric: a transposed `effects` is off by more than 2 * tol
    beta <- matrix(data = c(-0.50, 0.45, 0, -0.40), nrow = k)
    alpha <- c(-beta %*% mu)
    psi <- 0.10 * diag(x = k)
    psi_l <- t(x = chol(x = psi))
    mu0 <- simStateSpace::LinSDEMeanEta(
      phi = beta,
      iota = alpha
    )
    sigma0 <- simStateSpace::LinSDECovEta(
      phi = beta,
      sigma = psi
    )
    sigma0_ldl <- LDL(x = sigma0)
    sigma0_l <- t(x = chol(x = sigma0))
    nu <- rep(x = 0, times = k)
    lambda <- diag(x = k)
    theta <- matrix(data = 0, nrow = k, ncol = k)
    sim <- simStateSpace::SimSSMLinSDEFixed(
      n = n,
      time = time,
      delta_t = 1,
      mu0 = mu0,
      sigma0_l = sigma0_l,
      iota = alpha,
      phi = beta,
      sigma_l = psi_l,
      nu = nu,
      lambda = lambda,
      theta_l = theta
    )
    data <- as.data.frame(x = sim)
    fit <- FitVARMxID(
      data = data,
      observed = paste0("y", seq_len(length.out = k)),
      id = "id",
      ct = TRUE,
      time = "time",
      center = TRUE,
      control = FitVARMxIDControl(seed = 42)
    )
    sav <- FitVARMxIDSave(
      data = data,
      observed = paste0("y", seq_len(length.out = k)),
      id = "id",
      path = tempdir(),
      ct = TRUE,
      time = "time",
      center = TRUE,
      control = FitVARMxIDControl(seed = 42, silent = TRUE)
    )
    if (ci) {
      print(x = fit)
      print(x = fit, means = TRUE)
      summary(object = fit)
      summary(object = fit, means = TRUE)
      stats::coef(object = fit)
      stats::vcov(object = fit)
      stats::vcov(object = fit, sqrt = TRUE)
      stats::confint(object = fit)
      stats::confint(object = fit, se = "model")
      plot(x = fit)
      plot(x = fit, se = "model")
      print(x = sav)
      print(x = sav, means = TRUE)
      summary(object = sav)
      summary(object = sav, means = TRUE)
      stats::coef(object = sav)
      stats::vcov(object = sav)
      stats::vcov(object = sav, sqrt = TRUE)
      stats::confint(object = sav)
      stats::confint(object = sav, se = "model")
      plot(x = sav)
      plot(x = sav, se = "model")
    }
    testthat::test_that(
      desc = paste(text, "FitVARMxIDSave() gives the fit of FitVARMxID()"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_equal(
          object = stats::coef(object = sav),
          expected = stats::coef(object = fit),
          tolerance = 1e-10
        )
        testthat::expect_equal(
          object = stats::vcov(object = sav),
          expected = stats::vcov(object = fit),
          tolerance = 1e-10
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "converged"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(converged(object = fit, prop = FALSE))
        )
        testthat::expect_true(
          object = converged(object = fit, prop = TRUE) == 1
        )
      }
    )
    mu0_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "mu0",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    sigma0_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "sigma0",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    mu_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "mu",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    alpha_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "alpha",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    beta_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "beta",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    psi_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "psi",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    nu_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "nu",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    lambda_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "lambda",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    theta_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "theta",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    testthat::test_that(
      desc = paste(text, "mu"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                mu
              ) - c(
                mu_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "alpha"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                alpha
              ) - c(
                alpha_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "beta"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                beta
              ) - c(
                beta_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "psi"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                psi
              ) - c(
                psi_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "nu"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                nu
              ) - c(
                nu_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "lambda"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                lambda
              ) - c(
                lambda_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "theta"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                theta
              ) - c(
                theta_hat
              )
            ) <= tol
          )
        )
      }
    )
  },
  text = "test-fitVARMxID-fitvarmxid-center-true-ct"
)
