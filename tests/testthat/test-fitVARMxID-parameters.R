## ---- test-fitVARMxID-parameters
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    set.seed(seed = 42)
    k <- 2
    observed <- c("pa", "na")
    data <- as.data.frame(
      x = simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 50,
        mu0 = rep(x = 0, times = k),
        sigma0_l = diag(x = k),
        alpha = rep(x = 0, times = k),
        beta = 0.3 * diag(x = k),
        psi_l = t(x = chol(x = 0.1 * diag(x = k)))
      )
    )
    names(x = data)[names(x = data) %in% c("y1", "y2")] <- observed
    fit <- FitVARMxID(
      data = data,
      observed = observed,
      id = "id",
      control = FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1)
    )
    testthat::test_that(
      desc = paste(text, "lookup"),
      code = {
        p <- Parameters(object = fit)
        testthat::expect_identical(
          object = p$parameter,
          expected = names(x = stats::coef(object = fit)[[1]])
        )
        testthat::expect_identical(
          object = p$block,
          expected = rep(
            x = c("setpoint", "effects", "noise"),
            times = c(2, 4, 3)
          )
        )
        testthat::expect_identical(
          object = unlist(x = p[p$parameter == "beta[1,2]", c("to", "from")]),
          expected = c(to = "pa", from = "na")
        )
        testthat::expect_true(
          object = all(is.na(x = p$from[p$block == "setpoint"]))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "summary columns"),
      code = {
        s <- summary(object = fit)
        testthat::expect_s3_class(object = s, class = "summary.varmxid")
        testthat::expect_identical(
          object = names(x = s),
          expected = c("id", "block", "parameter", "to", "from", "est")
        )
        testthat::expect_identical(object = nrow(x = s), expected = 2L * 9L)
        testthat::expect_equal(
          object = s$est[s$id == "1"],
          expected = unname(obj = stats::coef(object = fit)[[1]])
        )
        m <- summary(object = fit, means = TRUE)
        testthat::expect_identical(
          object = names(x = m),
          expected = c("block", "parameter", "to", "from", "est")
        )
        testthat::expect_equal(
          object = m$est,
          expected = unname(
            obj = colMeans(
              x = do.call(what = "rbind", args = stats::coef(object = fit))
            )
          )
        )
        testthat::expect_identical(
          object = summary(object = fit, noise = FALSE, means = TRUE)$block,
          expected = rep(x = c("setpoint", "effects"), times = c(2, 4))
        )
        testthat::expect_output(object = print(x = fit), regexp = "Convergence")
      }
    )
    testthat::test_that(
      desc = paste(text, "internal lookup, all blocks"),
      code = {
        p <- fitVARMxID:::.FitVARMxIDParameters(
          parnames = c("alpha[1,1]", "nu[2,1]", "theta[2,1]", "psi[1,1]"),
          observed = observed
        )
        testthat::expect_identical(
          object = p$block,
          expected = c("intercept", "obs_intercept", "error", "noise")
        )
        testthat::expect_identical(
          object = p$to,
          expected = c("pa", "na", "na", "pa")
        )
        testthat::expect_identical(
          object = p$from,
          expected = c(NA, NA, "pa", "pa")
        )
      }
    )
  },
  text = "test-fitVARMxID-parameters"
)
