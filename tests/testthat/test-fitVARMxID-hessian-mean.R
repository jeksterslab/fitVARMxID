## ---- test-fitVARMxID-hessian-mean
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::test_that(
      desc = paste(text, "the step and the means, close to instability"),
      code = {
        testthat::skip_on_cran()
        k <- 2
        n <- 1000
        iden <- diag(x = k)
        beta <- matrix(data = c(0.995, 0.003, 0, 0.995), nrow = k)
        set.seed(seed = 1)
        y <- matrix(data = 0, nrow = n, ncol = k)
        for (t in seq_len(length.out = n)[-1]) {
          y[t, ] <- beta %*% y[t - 1, ] + stats::rnorm(n = k)
        }
        fit <- FitVARMxID(
          data = data.frame(id = 1, y1 = y[, 1], y2 = y[, 2]),
          observed = c("y1", "y2"),
          id = "id",
          center = TRUE,
          control = FitVARMxIDControl(
            seed = 1,
            ncores = 1,
            scale = FALSE,
            silent = TRUE
          )
        )
        testthat::expect_true(object = fit$converged[[1]])
        model <- fit$output[[1]]
        beta <- model$beta$values
        # the step is a fifth of the distance to instability, over 1000
        margin <- 1 - max(Mod(z = eigen(x = beta)$values))
        step <- fitVARMxID:::.FitVARMxIDHessianRule(model = model)
        testthat::expect_lt(object = step, expected = 1e-5)
        testthat::expect_equal(
          object = step,
          expected = max(1e-7, 0.2 * margin / 1000),
          tolerance = 1e-8
        )
        # the Hessian of -2LL for the means has a closed form
        psi <- fitVARMxID:::.MxHelperSoftplus(x = model$psi_d$values[, 1])
        l <- model$psi_l$values
        diag(x = l) <- 1
        psi <- l %*% diag(x = psi) %*% t(x = l)
        sigma0 <- matrix(
          data = solve(a = diag(x = k * k) - beta %x% beta, b = c(psi)),
          nrow = k
        )
        exact <- 2 * (
          solve(a = sigma0) +
            (n - 1) * t(x = iden - beta) %*% solve(a = psi) %*% (iden - beta)
        )
        means <- c(model$mu$labels)
        testthat::expect_equal(
          object = unname(obj = model$output$hessian[means, means]),
          expected = unname(obj = exact),
          tolerance = 1e-5
        )
        # the covariance matrix and the standard errors go with it
        testthat::expect_equal(
          object = model$output$vcov,
          expected = 2 * solve(a = model$output$hessian),
          tolerance = 1e-6
        )
        testthat::expect_equal(
          object = c(model$output$standardErrors),
          expected = unname(obj = sqrt(x = diag(x = model$output$vcov))),
          tolerance = 1e-8
        )
        # no usable Hessian: the model comes back as it is
        model@output$hessian <- NULL
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDHessianMean(model = model),
          expected = model
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "no change without free means"),
      code = {
        testthat::skip_on_cran()
        set.seed(seed = 1)
        fit <- FitVARMxID(
          data = data.frame(
            id = 1,
            y1 = stats::rnorm(n = 100),
            y2 = stats::rnorm(n = 100)
          ),
          observed = c("y1", "y2"),
          id = "id",
          center = FALSE,
          control = FitVARMxIDControl(
            seed = 1,
            ncores = 1,
            silent = TRUE
          )
        )
        model <- fit$output[[1]]
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDHessianMean(model = model),
          expected = model
        )
        # far from instability: the largest step
        testthat::expect_equal(
          object = fitVARMxID:::.FitVARMxIDHessianRule(model = model),
          expected = 1e-5
        )
      }
    )
  },
  text = "test-fitVARMxID-hessian-mean"
)
