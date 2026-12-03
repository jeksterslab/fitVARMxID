## ---- test-fitVARMxID-fitvarmxid-nu-theta-mu0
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
    psi_ldl <- LDL(x = psi)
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
    nu <- stats::runif(n = k)
    lambda <- diag(x = k)
    theta <- 0.10 * diag(x = k)
    theta_l <- t(x = chol(x = theta))
    sim <- simStateSpace::SimSSMFixed(
      n = n,
      time = time,
      mu0 = mu0,
      sigma0_l = sigma0_l,
      alpha = alpha,
      beta = beta,
      psi_l = psi_l,
      nu = nu,
      lambda = lambda,
      theta_l = theta_l
    )
    data <- as.data.frame(x = sim)
    fit <- FitVARMxID(
      data = data,
      observed = paste0("y", seq_len(length.out = k)),
      id = "id",
      center = FALSE,
      error = "full",
      free = list(
        intercept = FALSE,
        noise = FALSE,
        obs_intercept = TRUE
      ),
      values = list(
        intercept = alpha,
        noise = psi,
        error = diag(x = Softplus(x = 1), nrow = k)
      ),
      control = FitVARMxIDControl(seed = 42)
    )
    sav <- FitVARMxIDSave(
      data = data,
      observed = paste0("y", seq_len(length.out = k)),
      id = "id",
      path = tempdir(),
      center = FALSE,
      error = "full",
      free = list(
        intercept = FALSE,
        noise = FALSE,
        obs_intercept = TRUE
      ),
      values = list(
        intercept = alpha,
        noise = psi,
        error = diag(x = Softplus(x = 1), nrow = k)
      ),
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
    testthat::test_that(
      desc = paste(text, "mu0 not reported"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_false(
          object = any(
            grepl(
              pattern = "^mu0",
              x = names(x = stats::coef(object = fit)[[1]])
            )
          )
        )
        testthat::expect_false(
          object = any(
            grepl(
              pattern = "^mu0",
              x = rownames(x = stats::vcov(object = fit)[[1]])
            )
          )
        )
        testthat::expect_true(
          object = any(
            grepl(
              pattern = "^nu\\[",
              x = names(x = stats::coef(object = fit)[[1]])
            )
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "FitVARMxID and FitVARMxIDSave"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_equal(
          object = unname(obj = stats::coef(object = fit)),
          expected = unname(obj = stats::coef(object = sav))
        )
      }
    )
    mu0_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            c(
              OpenMx::mxEvalByName(
                name = "mu0",
                model = fit$output[[i]]
              )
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
            c(
              OpenMx::mxEvalByName(
                name = "sigma0",
                model = fit$output[[i]]
              )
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
            c(
              OpenMx::mxEvalByName(
                name = "mu",
                model = fit$output[[i]]
              )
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
            c(
              OpenMx::mxEvalByName(
                name = "alpha",
                model = fit$output[[i]]
              )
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
            c(
              OpenMx::mxEvalByName(
                name = "beta",
                model = fit$output[[i]]
              )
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
            c(
              OpenMx::mxEvalByName(
                name = "psi",
                model = fit$output[[i]]
              )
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
            c(
              OpenMx::mxEvalByName(
                name = "nu",
                model = fit$output[[i]]
              )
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
            c(
              OpenMx::mxEvalByName(
                name = "lambda",
                model = fit$output[[i]]
              )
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
            c(
              OpenMx::mxEvalByName(
                name = "theta",
                model = fit$output[[i]]
              )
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
  text = "test-fitVARMxID-fitvarmxid-nu-theta-mu0"
)
