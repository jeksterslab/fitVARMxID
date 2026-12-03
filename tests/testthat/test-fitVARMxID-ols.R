## ---- test-fitVARMxID-ols
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(seed = 42)
    k <- 2
    observed <- paste0("y", seq_len(length.out = k))
    beta <- matrix(
      data = c(0.50, 0.20, -0.10, 0.40),
      nrow = k
    )
    mu <- c(1, 2)
    data <- as.data.frame(
      x = simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 80,
        mu0 = mu,
        sigma0_l = diag(x = k),
        alpha = c((diag(x = k) - beta) %*% mu),
        beta = beta,
        psi_l = t(
          x = chol(x = matrix(data = c(0.20, 0.05, 0.05, 0.10), nrow = k))
        )
      )
    )
    data$y1[c(10, 30)] <- NA
    d1 <- data[data$id == 1, ]
    n <- nrow(x = d1)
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
    lm_coef <- stats::coef(object = lm_fit)
    lm_resid <- stats::resid(object = lm_fit)
    lm_psi <- crossprod(x = lm_resid) / nrow(x = lm_resid)
    fit <- fitVARMxID::FitVARMxID(
      data = data,
      observed = observed,
      id = "id",
      center = FALSE,
      method = "ols",
      control = FitVARMxIDControl(silent = TRUE)
    )
    testthat::test_that(
      desc = paste(text, "lm"),
      code = {
        est <- stats::coef(object = fit)[["1"]]
        testthat::expect_equal(
          object = unname(obj = est[1:6]),
          expected = unname(obj = c(lm_coef[1, ], t(x = lm_coef[2:3, ]))),
          tolerance = 1e-8
        )
        testthat::expect_equal(
          object = unname(obj = est[7:9]),
          expected = lm_psi[lower.tri(x = lm_psi, diag = TRUE)],
          tolerance = 1e-8
        )
        # lm uses the divisor n - p
        se_lm <- sqrt(x = diag(x = stats::vcov(object = lm_fit))) *
          sqrt(x = (nrow(x = pairs) - 3) / nrow(x = pairs))
        testthat::expect_equal(
          object = unname(
            obj = sqrt(x = diag(x = stats::vcov(object = fit)[["1"]]))[1:6]
          ),
          expected = unname(obj = se_lm[c(1, 4, 2, 5, 3, 6)]),
          tolerance = 1e-8
        )
        testthat::expect_identical(
          object = fit$output[["1"]]$n,
          expected = nrow(x = pairs)
        )
        testthat::expect_identical(
          object = fit$fitting$step,
          expected = c("ols", "ols")
        )
        testthat::expect_identical(
          object = fit$fitting$criterion,
          expected = c(NA_character_, NA_character_)
        )
        testthat::expect_identical(
          object = fit$fitting$boundary,
          expected = c(FALSE, FALSE)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "center = TRUE"),
      code = {
        fit_mu <- fitVARMxID::FitVARMxID(
          data = data,
          observed = observed,
          id = "id",
          center = TRUE,
          method = "ols",
          control = FitVARMxIDControl(silent = TRUE)
        )
        alpha_hat <- stats::coef(object = fit)[["1"]][1:2]
        beta_hat <- matrix(
          data = stats::coef(object = fit)[["1"]][3:6],
          nrow = k
        )
        testthat::expect_equal(
          object = unname(obj = stats::coef(object = fit_mu)[["1"]][1:2]),
          expected = unname(
            obj = c(solve(a = diag(x = k) - beta_hat) %*% alpha_hat)
          )
        )
        testthat::expect_identical(
          object = names(x = stats::coef(object = fit_mu)[["1"]]),
          expected = c(
            "mu[1,1]", "mu[2,1]",
            "beta[1,1]", "beta[2,1]", "beta[1,2]", "beta[2,2]",
            "psi[1,1]", "psi[2,1]", "psi[2,2]"
          )
        )
        ci <- stats::confint(object = fit_mu)
        testthat::expect_identical(
          object = dim(x = ci[["1"]]),
          expected = c(9L, 6L)
        )
        se_model <- stats::vcov(object = fit_mu, sqrt = TRUE)[["1"]]
        testthat::expect_true(
          object = all(is.finite(x = se_model) & se_model > 0)
        )
        testthat::expect_s3_class(
          object = summary(object = fit_mu),
          class = "summary.varmxid"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "fixed intercept, diagonal psi, fixed beta"),
      code = {
        fit_fixed <- fitVARMxID::FitVARMxID(
          data = data,
          observed = observed,
          id = "id",
          center = TRUE,
          noise = "diag",
          free = list(setpoint = FALSE),
          values = list(setpoint = mu),
          method = "ols",
          control = FitVARMxIDControl(silent = TRUE)
        )
        testthat::expect_identical(
          object = names(x = stats::coef(object = fit_fixed)[["1"]]),
          expected = c(
            "beta[1,1]", "beta[2,1]", "beta[1,2]", "beta[2,2]",
            "psi[1,1]", "psi[2,2]"
          )
        )
        testthat::expect_identical(
          object = fit_fixed$se,
          expected = "model"
        )
        fit_beta <- fitVARMxID::FitVARMxID(
          data = data,
          observed = observed,
          id = "id",
          center = FALSE,
          free = list(effects = FALSE),
          values = list(effects = beta),
          method = "ols",
          control = FitVARMxIDControl(silent = TRUE)
        )
        testthat::expect_identical(
          object = names(x = stats::coef(object = fit_beta)[["1"]]),
          expected = c(
            "alpha[1,1]",
            "alpha[2,1]",
            "psi[1,1]",
            "psi[2,1]",
            "psi[2,2]"
          )
        )
        # alpha = mean of y_t - beta y_{t - 1}
        z <- as.matrix(x = pairs[, c("y1", "y2")]) -
          as.matrix(x = pairs[, c("l1", "l2")]) %*% t(x = beta)
        testthat::expect_equal(
          object = unname(obj = stats::coef(object = fit_beta)[["1"]][1:2]),
          expected = unname(obj = colMeans(x = z))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "too few pairs; not stable"),
      code = {
        short <- data[data$id == 1, ][1:4, ]
        short$id <- 3
        testthat::expect_warning(
          object = fit_short <- fitVARMxID::FitVARMxID(
            data = rbind(data, short),
            observed = observed,
            id = "id",
            method = "ols",
            control = FitVARMxIDControl(silent = TRUE)
          ),
          regexp = "1 of 3 ids did not converge or were skipped \\(data: 1\\)"
        )
        testthat::expect_identical(
          object = unname(obj = fit_short$converged),
          expected = c(TRUE, TRUE, FALSE)
        )
        # explosive: y_t = 1.05 y_{t - 1} + e_t
        e <- matrix(data = stats::rnorm(n = 200), ncol = 2)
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
          object = fitVARMxID::FitVARMxID(
            data = walk,
            observed = observed,
            id = "id",
            method = "ols",
            control = FitVARMxIDControl(silent = TRUE)
          ),
          regexp = "not stable"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "unsupported options"),
      code = {
        bad <- list(
          list(ct = TRUE, time = "time"),
          list(error = "diag"),
          list(error = "full"),
          list(
            center = TRUE,
            free = list(setpoint = FALSE, obs_intercept = TRUE)
          ),
          list(free = list(setpoint = c(TRUE, FALSE))),
          list(center = FALSE, free = list(intercept = c(TRUE, FALSE))),
          list(free = list(noise = FALSE)),
          list(
            free = list(
              noise = matrix(data = c(TRUE, FALSE, FALSE, FALSE), nrow = 2)
            )
          ),
          list(free = list(noise = diag(x = 2) == 1)),
          list(equal = list(noise = TRUE))
        )
        for (b in bad) {
          testthat::expect_error(
            object = do.call(
              what = fitVARMxID::FitVARMxID,
              args = c(
                list(
                  data = data,
                  observed = observed,
                  id = "id",
                  method = "ols",
                  control = FitVARMxIDControl(silent = TRUE)
                ),
                b
              )
            ),
            regexp = "method = \"ml\""
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "OpenMx conditional on the first observation"),
      code = {
        testthat::skip_on_cran()
        d2 <- data[data$id == 2, ]
        y0 <- unlist(x = d2[1, observed])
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
            free = list(effects = bf),
            method = "ols",
            control = FitVARMxIDControl(silent = TRUE)
          )
          fit_ml <- fitVARMxID::FitVARMxID(
            data = d2[-1, ],
            observed = observed,
            id = "id",
            center = TRUE,
            initial = "values",
            free = list(effects = bf),
            values = list(
              init_mean = y0,
              init_cov = diag(x = 1e-6, nrow = k)
            ),
            control = FitVARMxIDControl(seed = 42, silent = TRUE)
          )
          testthat::expect_equal(
            object = stats::coef(object = fit_ols)[["2"]],
            expected = stats::coef(object = fit_ml)[["2"]],
            tolerance = 1e-6
          )
          testthat::expect_equal(
            object = stats::vcov(object = fit_ols, sqrt = TRUE)[["2"]],
            expected = stats::vcov(object = fit_ml, sqrt = TRUE)[["2"]],
            tolerance = 1e-3
          )
          testthat::expect_equal(
            object = fit_ols$output[["2"]]$m2ll,
            expected = fit_ml$output[["2"]]$output$minimum,
            tolerance = 1e-6
          )
        }
      }
    )
  },
  text = "test-fitVARMxID-ols"
)
