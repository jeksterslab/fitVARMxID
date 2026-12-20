## ---- test-fitVARMxID-fitvarmxid-trigger-ensure-good-hessian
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
      time <- 100
      tol <- 1.00
    }
    k <- 2
    alpha <- rep(x = 0, times = k)
    beta <- diag(
      x = c(-0.50, 0.50),
      nrow = k
    )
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
    fit <- FitVARMxID(
      data = data,
      observed = paste0("y", seq_len(length.out = k)),
      id = "id",
      center = TRUE,
      lbound = list(
        effects = matrix(
          data = c(
            -0.50, NA,
            NA, -0.50
          ),
          nrow = 2,
          ncol = 2
        )
      ),
      ubound = list(
        effects = matrix(
          data = c(
            0.50, NA,
            NA, 0.50
          ),
          nrow = 2,
          ncol = 2
        )
      ),
      control = FitVARMxIDControl(seed = 42)
    )
    sav <- FitVARMxIDSave(
      data = data,
      observed = paste0("y", seq_len(length.out = k)),
      id = "id",
      path = tempdir(),
      center = TRUE,
      lbound = list(
        effects = matrix(
          data = c(
            -0.50, NA,
            NA, -0.50
          ),
          nrow = 2,
          ncol = 2
        )
      ),
      ubound = list(
        effects = matrix(
          data = c(
            0.50, NA,
            NA, 0.50
          ),
          nrow = 2,
          ncol = 2
        )
      ),
      control = FitVARMxIDControl(seed = 42, silent = TRUE)
    )
    testthat::test_that(
      desc = paste(text, "converged"),
      code = {
        testthat::skip_on_cran()
        # the true effects are at the bounds: an id at a bound of the
        # user did not converge, and its bounds are unchanged
        for (x in list(fit, sav)) {
          at <- !is.na(x = x$diagnostics$at_bounds)
          testthat::expect_true(
            object = any(at)
          )
          testthat::expect_identical(
            object = unname(obj = converged(object = x)),
            expected = !at
          )
          testthat::expect_true(
            object = all(x$diagnostics$reason[at] == "bounds")
          )
          for (m in x$output) {
            testthat::expect_identical(
              object = unname(obj = diag(x = m$beta$ubound)),
              expected = c(0.5, 0.5)
            )
          }
        }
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
  text = "test-fitVARMxID-fitvarmxid-trigger-ensure-good-hessian"
)
