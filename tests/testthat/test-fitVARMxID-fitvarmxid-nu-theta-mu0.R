## ---- test-fitVARMxID-fitvarmxid-nu-theta-mu0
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
    if (identical(Sys.getenv("GITHUB_TEST"), "true")) {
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
    beta <- 0.50 * diag(k)
    mu <- c(solve(diag(k) - beta) %*% alpha)
    psi <- 0.10 * diag(k)
    psi_ldl <- LDL(psi)
    psi_l <- t(chol(psi))
    mu0 <- simStateSpace::SSMMeanEta(
      beta = beta,
      alpha = alpha
    )
    sigma0 <- simStateSpace::SSMCovEta(
      beta = beta,
      psi = psi
    )
    sigma0 <- 0.5 * (sigma0 + t(sigma0))
    sigma0_l <- t(chol(sigma0))
    nu <- stats::runif(n = k)
    lambda <- diag(k)
    theta <- 0.10 * diag(k)
    theta_l <- t(chol(theta))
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
    data <- as.data.frame(sim)
    fit <- FitVARMxID(
      data = data,
      observed = paste0("y", seq_len(k)),
      id = "id",
      center = FALSE,
      alpha_fixed = TRUE,
      alpha_values = alpha,
      psi_fixed = TRUE,
      psi_d_values = psi_ldl$uc_d,
      psi_l_values = psi_ldl$s_l,
      nu_fixed = FALSE,
      theta_fixed = FALSE,
      theta_diag = FALSE,
      theta_d_values = rep(x = 1, times = k),
      mu0_fixed = FALSE,
      mu0_values = mu0,
      robust = FALSE,
      seed = 42
    )
    sav <- FitVARMxIDSave(
      data = data,
      observed = paste0("y", seq_len(k)),
      id = "id",
      center = FALSE,
      alpha_fixed = TRUE,
      alpha_values = alpha,
      psi_fixed = TRUE,
      psi_d_values = psi_ldl$uc_d,
      psi_l_values = psi_ldl$s_l,
      nu_fixed = FALSE,
      theta_fixed = FALSE,
      theta_diag = FALSE,
      theta_d_values = rep(x = 1, times = k),
      mu0_fixed = FALSE,
      mu0_values = mu0,
      robust = FALSE,
      seed = 42,
      silent = TRUE
    )
    if (ci) {
      print(fit)
      print(fit, means = TRUE)
      summary(fit)
      summary(fit, means = TRUE)
      coef(fit)
      vcov(fit)
      vcov(fit, robust = TRUE)
      confint(fit)
      confint(fit, robust = TRUE)
      plot(fit)
      plot(fit, robust = TRUE)
      print(sav)
      print(sav, means = TRUE)
      summary(sav)
      summary(sav, means = TRUE)
      coef(sav)
      vcov(sav)
      vcov(sav, robust = TRUE)
      confint(sav)
      confint(sav, robust = TRUE)
      plot(sav)
      plot(sav, robust = TRUE)
    }
    testthat::test_that(
      paste(text, "converged"),
      {
        testthat::skip_on_cran()
        testthat::expect_true(
          all(converged(fit, prop = FALSE))
        )
        testthat::expect_true(
          converged(fit, prop = TRUE) == 1
        )
      }
    )
    testthat::test_that(
      paste(text, "mu0 not reported"),
      {
        testthat::skip_on_cran()
        testthat::expect_false(
          any(
            grepl(
              pattern = "^mu0",
              x = names(coef(fit)[[1]])
            )
          )
        )
        testthat::expect_false(
          any(
            grepl(
              pattern = "^mu0",
              x = rownames(vcov(fit)[[1]])
            )
          )
        )
        testthat::expect_true(
          any(
            grepl(
              pattern = "^nu\\[",
              x = names(coef(fit)[[1]])
            )
          )
        )
      }
    )
    testthat::test_that(
      paste(text, "FitVARMxID and FitVARMxIDSave"),
      {
        testthat::skip_on_cran()
        testthat::expect_equal(
          unname(coef(fit)),
          unname(coef(sav))
        )
      }
    )
    library(OpenMx)
    mu0_hat <- colMeans(
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(n),
          FUN = function(i) {
            c(
              mxEvalByName(
                name = "mu0",
                model = fit$output[[i]]
              )
            )
          }
        )
      )
    )
    sigma0_hat <- colMeans(
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(n),
          FUN = function(i) {
            c(
              mxEvalByName(
                name = "sigma0",
                model = fit$output[[i]]
              )
            )
          }
        )
      )
    )
    mu_hat <- colMeans(
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(n),
          FUN = function(i) {
            c(
              mxEvalByName(
                name = "mu",
                model = fit$output[[i]]
              )
            )
          }
        )
      )
    )
    alpha_hat <- colMeans(
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(n),
          FUN = function(i) {
            c(
              mxEvalByName(
                name = "alpha",
                model = fit$output[[i]]
              )
            )
          }
        )
      )
    )
    beta_hat <- colMeans(
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(n),
          FUN = function(i) {
            c(
              mxEvalByName(
                name = "beta",
                model = fit$output[[i]]
              )
            )
          }
        )
      )
    )
    psi_hat <- colMeans(
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(n),
          FUN = function(i) {
            c(
              mxEvalByName(
                name = "psi",
                model = fit$output[[i]]
              )
            )
          }
        )
      )
    )
    nu_hat <- colMeans(
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(n),
          FUN = function(i) {
            c(
              mxEvalByName(
                name = "nu",
                model = fit$output[[i]]
              )
            )
          }
        )
      )
    )
    lambda_hat <- colMeans(
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(n),
          FUN = function(i) {
            c(
              mxEvalByName(
                name = "lambda",
                model = fit$output[[i]]
              )
            )
          }
        )
      )
    )
    theta_hat <- colMeans(
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(n),
          FUN = function(i) {
            c(
              mxEvalByName(
                name = "theta",
                model = fit$output[[i]]
              )
            )
          }
        )
      )
    )
    testthat::test_that(
      paste(text, "mu"),
      {
        testthat::skip_on_cran()
        testthat::expect_true(
          all(
            abs(
              c(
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
      paste(text, "alpha"),
      {
        testthat::skip_on_cran()
        testthat::expect_true(
          all(
            abs(
              c(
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
      paste(text, "beta"),
      {
        testthat::skip_on_cran()
        testthat::expect_true(
          all(
            abs(
              c(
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
      paste(text, "psi"),
      {
        testthat::skip_on_cran()
        testthat::expect_true(
          all(
            abs(
              c(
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
      paste(text, "nu"),
      {
        testthat::skip_on_cran()
        testthat::expect_true(
          all(
            abs(
              c(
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
      paste(text, "lambda"),
      {
        testthat::skip_on_cran()
        testthat::expect_true(
          all(
            abs(
              c(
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
      paste(text, "theta"),
      {
        testthat::skip_on_cran()
        testthat::expect_true(
          all(
            abs(
              c(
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
