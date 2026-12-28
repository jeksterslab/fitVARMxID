## ---- test-external-fitVARMxID-plateau
# A variance that stops at its starting value near zero (spec
# 2026-12-23-plateau-restart). Replication 86 of the condition
# dt-error-units in .sim/ (seed 286): the Yule-Walker start of
# `theta[2,2]` is at its floor, where the gradient of its parameter is
# zero, and the fit stayed there, 0.018 above the lowest -2LL.
# The reference is the lowest value found by optim() with a Kalman
# filter in base R (6321.1054, `theta[2,2]` = 0.0315).
# Run before every release, in the image, with testthat::test_file().
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    seed <- 286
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
      theta_l = sqrt(x = 0.3 * diag(x = 2)),
      type = 0
    )
    data <- as.data.frame(x = sim)
    data$id <- 1
    Fit <- function(scale) {
      fitVARMxID::FitVARMxID(
        data = data,
        observed = c("y1", "y2"),
        id = "id",
        error = "diag",
        control = fitVARMxID::FitVARMxIDControl(
          seed = seed,
          silent = TRUE,
          ncores = 1,
          scale = scale
        )
      )
    }
    for (scale in c(TRUE, FALSE)) {
      testthat::test_that(
        paste(text, "scale", scale),
        {
          fit <- Fit(scale = scale)
          testthat::expect_true(object = all(fit$converged))
          testthat::expect_equal(
            object = fit$diagnostics$minus2ll,
            expected = 6321.1054,
            tolerance = 1e-4,
            scale = 1
          )
          testthat::expect_equal(
            object = stats::coef(object = fit)[[1]][["theta[2,2]"]],
            expected = 0.0315,
            tolerance = 1e-3,
            scale = 1
          )
          testthat::expect_identical(
            object = as.character(x = fit$diagnostics$step),
            expected = "restart"
          )
          testthat::expect_true(
            object = is.na(x = fit$diagnostics$var_near_zero)
          )
        }
      )
    }
  },
  text = "test-external-fitVARMxID-plateau"
)
