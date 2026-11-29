## ---- test-fitVARMxID-ols
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(42)
    k <- 2
    observed <- paste0("y", seq_len(k))
    beta <- matrix(
      data = c(0.50, 0.20, -0.10, 0.40),
      nrow = k
    )
    mu <- c(1, 2)
    data <- as.data.frame(
      simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 80,
        mu0 = mu,
        sigma0_l = diag(k),
        alpha = c((diag(k) - beta) %*% mu),
        beta = beta,
        psi_l = t(chol(matrix(data = c(0.20, 0.05, 0.05, 0.10), nrow = k)))
      )
    )
    data$y1[c(10, 30)] <- NA
    d1 <- data[data$id == 1, ]
    n <- nrow(d1)
    pairs <- data.frame(
      y1 = d1$y1[-1],
      y2 = d1$y2[-1],
      l1 = d1$y1[-n],
      l2 = d1$y2[-n]
    )
    pairs <- pairs[stats::complete.cases(pairs), ]
    lm_fit <- stats::lm(
      formula = cbind(y1, y2) ~ l1 + l2,
      data = pairs
    )
    lm_coef <- stats::coef(lm_fit)
    lm_resid <- stats::resid(lm_fit)
    lm_psi <- crossprod(lm_resid) / nrow(lm_resid)
    fit <- fitVARMxID::FitVARMxID(
      data = data,
      observed = observed,
      id = "id",
      center = FALSE,
      method = "ols",
      silent = TRUE
    )
    testthat::test_that(
      paste(text, "lm"),
      {
        est <- stats::coef(fit)[["1"]]
        testthat::expect_equal(
          unname(est[1:6]),
          unname(c(lm_coef[1, ], t(lm_coef[2:3, ]))),
          tolerance = 1e-8
        )
        testthat::expect_equal(
          unname(est[7:9]),
          lm_psi[lower.tri(lm_psi, diag = TRUE)],
          tolerance = 1e-8
        )
        # lm uses the divisor n - p
        se_lm <- sqrt(diag(stats::vcov(lm_fit))) *
          sqrt((nrow(pairs) - 3) / nrow(pairs))
        testthat::expect_equal(
          unname(sqrt(diag(stats::vcov(fit)[["1"]]))[1:6]),
          unname(se_lm[c(1, 4, 2, 5, 3, 6)]),
          tolerance = 1e-8
        )
        testthat::expect_identical(
          fit$output[["1"]]$n,
          nrow(pairs)
        )
        testthat::expect_identical(
          fit$fitting$step,
          c("ols", "ols")
        )
        testthat::expect_identical(
          fit$fitting$criterion,
          c(NA_character_, NA_character_)
        )
        testthat::expect_identical(
          fit$fitting$boundary,
          c(FALSE, FALSE)
        )
      }
    )
    testthat::test_that(
      paste(text, "center = TRUE"),
      {
        fit_mu <- fitVARMxID::FitVARMxID(
          data = data,
          observed = observed,
          id = "id",
          center = TRUE,
          method = "ols",
          silent = TRUE
        )
        alpha_hat <- stats::coef(fit)[["1"]][1:2]
        beta_hat <- matrix(
          data = stats::coef(fit)[["1"]][3:6],
          nrow = k
        )
        testthat::expect_equal(
          unname(stats::coef(fit_mu)[["1"]][1:2]),
          unname(c(solve(diag(k) - beta_hat) %*% alpha_hat))
        )
        testthat::expect_identical(
          names(stats::coef(fit_mu)[["1"]]),
          c(
            "mu[1,1]", "mu[2,1]",
            "beta[1,1]", "beta[2,1]", "beta[1,2]", "beta[2,2]",
            "psi[1,1]", "psi[2,1]", "psi[2,2]"
          )
        )
        ci <- stats::confint(fit_mu)
        testthat::expect_identical(
          dim(ci[["1"]]),
          c(9L, 6L)
        )
        se_robust <- stats::vcov(fit_mu, robust = TRUE, se = TRUE)[["1"]]
        testthat::expect_true(
          all(is.finite(se_robust) & se_robust > 0)
        )
        testthat::expect_s3_class(
          summary(fit_mu),
          "summary.varmxid"
        )
      }
    )
    testthat::test_that(
      paste(text, "fixed intercept, diagonal psi, fixed beta"),
      {
        fit_fixed <- fitVARMxID::FitVARMxID(
          data = data,
          observed = observed,
          id = "id",
          center = TRUE,
          mu_fixed = TRUE,
          mu_values = mu,
          psi_diag = TRUE,
          method = "ols",
          robust = TRUE,
          silent = TRUE
        )
        testthat::expect_identical(
          names(stats::coef(fit_fixed)[["1"]]),
          c(
            "beta[1,1]", "beta[2,1]", "beta[1,2]", "beta[2,2]",
            "psi[1,1]", "psi[2,2]"
          )
        )
        testthat::expect_length(
          fit_fixed$robust,
          2
        )
        fit_beta <- fitVARMxID::FitVARMxID(
          data = data,
          observed = observed,
          id = "id",
          center = FALSE,
          beta_fixed = TRUE,
          beta_values = beta,
          method = "ols",
          silent = TRUE
        )
        testthat::expect_identical(
          names(stats::coef(fit_beta)[["1"]]),
          c("alpha[1,1]", "alpha[2,1]", "psi[1,1]", "psi[2,1]", "psi[2,2]")
        )
        # alpha = mean of y_t - beta y_{t - 1}
        z <- as.matrix(pairs[, c("y1", "y2")]) -
          as.matrix(pairs[, c("l1", "l2")]) %*% t(beta)
        testthat::expect_equal(
          unname(stats::coef(fit_beta)[["1"]][1:2]),
          unname(colMeans(z))
        )
      }
    )
    testthat::test_that(
      paste(text, "too few pairs; not stable"),
      {
        short <- data[data$id == 1, ][1:4, ]
        short$id <- 3
        testthat::expect_warning(
          fit_short <- fitVARMxID::FitVARMxID(
            data = rbind(data, short),
            observed = observed,
            id = "id",
            method = "ols",
            silent = TRUE
          ),
          NA
        )
        testthat::expect_identical(
          unname(fit_short$converged),
          c(TRUE, TRUE, FALSE)
        )
        # explosive: y_t = 1.05 y_{t - 1} + e_t
        e <- matrix(data = stats::rnorm(200), ncol = 2)
        y <- e
        for (t in 2:100) {
          y[t, ] <- 1.05 * y[t - 1, ] + e[t, ]
        }
        walk <- data.frame(
          id = 1,
          y1 = y[, 1],
          y2 = y[, 2]
        )
        testthat::expect_warning(
          fitVARMxID::FitVARMxID(
            data = walk,
            observed = observed,
            id = "id",
            method = "ols",
            silent = TRUE
          ),
          "not stable"
        )
      }
    )
    testthat::test_that(
      paste(text, "unsupported options"),
      {
        bad <- list(
          list(ct = TRUE, time = "time"),
          list(theta_fixed = FALSE),
          list(theta_d_values = c(0, 0)),
          list(center = TRUE, mu_fixed = TRUE, nu_fixed = FALSE),
          list(mu_free = c(TRUE, FALSE)),
          list(center = FALSE, alpha_free = c(TRUE, FALSE)),
          list(psi_fixed = TRUE),
          list(psi_d_free = c(TRUE, FALSE)),
          list(psi_l_free = matrix(data = FALSE, nrow = 2, ncol = 2)),
          list(psi_d_equal = TRUE)
        )
        for (b in bad) {
          testthat::expect_error(
            do.call(
              what = fitVARMxID::FitVARMxID,
              args = c(
                list(
                  data = data,
                  observed = observed,
                  id = "id",
                  method = "ols",
                  silent = TRUE
                ),
                b
              )
            ),
            "method = \"ml\""
          )
        }
      }
    )
    testthat::test_that(
      paste(text, "OpenMx conditional on the first observation"),
      {
        testthat::skip_on_cran()
        d2 <- data[data$id == 2, ]
        y0 <- unlist(d2[1, observed])
        beta_free <- matrix(
          data = c(TRUE, TRUE, FALSE, TRUE),
          nrow = k
        )
        for (bf in list(NULL, beta_free)) {
          fit_ols <- fitVARMxID::FitVARMxID(
            data = d2,
            observed = observed,
            id = "id",
            center = TRUE,
            beta_free = bf,
            method = "ols",
            silent = TRUE
          )
          fit_ml <- fitVARMxID::FitVARMxID(
            data = d2[-1, ],
            observed = observed,
            id = "id",
            center = TRUE,
            beta_free = bf,
            mu0_fixed = TRUE,
            mu0_func = FALSE,
            mu0_values = y0,
            sigma0_fixed = TRUE,
            sigma0_func = FALSE,
            sigma0_d_values = rep(x = log(expm1(1e-6)), times = k),
            sigma0_l_values = matrix(data = 0, nrow = k, ncol = k),
            seed = 42,
            silent = TRUE
          )
          testthat::expect_equal(
            stats::coef(fit_ols)[["2"]],
            stats::coef(fit_ml)[["2"]],
            tolerance = 1e-6
          )
          testthat::expect_equal(
            stats::vcov(fit_ols, se = TRUE)[["2"]],
            stats::vcov(fit_ml, se = TRUE)[["2"]],
            tolerance = 1e-3
          )
          testthat::expect_equal(
            fit_ols$output[["2"]]$m2ll,
            fit_ml$output[["2"]]$output$minimum,
            tolerance = 1e-6
          )
        }
      }
    )
  },
  text = "test-fitVARMxID-ols"
)
