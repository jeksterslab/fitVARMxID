## ---- test-fitVARMxID-stable
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::skip_on_cran()
    set.seed(seed = 1)
    k <- 2
    observed <- c("y1", "y2")
    control <- FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1)
    dt <- as.data.frame(
      x = simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 100,
        mu0 = rep(x = 0, times = k),
        sigma0_l = diag(x = k),
        alpha = rep(x = 0, times = k),
        beta = matrix(data = c(0.5, 0.2, 0, 0.4), nrow = k),
        psi_l = t(
          x = chol(x = matrix(data = c(0.1, 0.03, 0.03, 0.1), nrow = k))
        )
      )
    )
    Fit <- function(data = dt,
                    ...) {
      FitVARMxID(
        data = data,
        observed = observed,
        id = "id",
        control = control,
        ...
      )
    }
    Radius <- function(fit) {
      vapply(
        X = stats::coef(object = fit, setpoint = FALSE, noise = FALSE),
        FUN = function(x) {
          max(
            Mod(
              z = eigen(
                x = matrix(data = x, nrow = k),
                only.values = TRUE
              )$values
            )
          )
        },
        FUN.VALUE = numeric(length = 1)
      )
    }
    testthat::test_that(
      desc = paste(text, "DT full: the same fit as stable = FALSE"),
      code = {
        free <- Fit()
        stable <- Fit(stable = TRUE)
        testthat::expect_true(object = all(converged(object = stable)))
        testthat::expect_equal(
          object = stats::coef(object = stable),
          expected = stats::coef(object = free),
          tolerance = 1e-4
        )
        testthat::expect_equal(
          object = stats::vcov(object = stable, sqrt = TRUE),
          expected = stats::vcov(object = free, sqrt = TRUE),
          tolerance = 1e-3
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "DT diagonal and triangular: closed form"),
      code = {
        diagonal <- Fit(
          stable = TRUE,
          noise = "diag",
          free = list(effects = diag(x = k) == 1)
        )
        testthat::expect_identical(
          object = names(x = stats::coef(object = diagonal)[[1]])[3:4],
          expected = c("beta[1,1]", "beta[2,2]")
        )
        lower <- Fit(
          stable = TRUE,
          free = list(effects = lower.tri(x = diag(x = k), diag = TRUE))
        )
        testthat::expect_true(object = all(converged(object = lower)))
        beta <- OpenMx::mxEvalByName(
          name = "beta",
          model = lower$output[[1]],
          compute = TRUE
        )
        testthat::expect_equal(object = beta[1, 2], expected = 0)
        testthat::expect_true(
          object = all(converged(object = lower, details = TRUE)$stationary)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "DT near a unit root: stable estimates"),
      code = {
        .SkipSlow()
        near <- as.data.frame(
          x = simStateSpace::SimSSMVARFixed(
            n = 5,
            time = 30,
            mu0 = rep(x = 0, times = k),
            sigma0_l = diag(x = k),
            alpha = rep(x = 0, times = k),
            beta = 0.995 * diag(x = k),
            psi_l = 0.3 * diag(x = k)
          )
        )
        fit <- suppressWarnings(
          expr = Fit(
            data = near,
            stable = TRUE,
            initial = "diffuse"
          )
        )
        testthat::expect_true(
          object = all(Radius(fit = fit) < 1)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "CT full: Lyapunov identity, same fit"),
      code = {
        ct <- as.data.frame(
          x = simStateSpace::SimSSMOUFixed(
            n = 2,
            time = 100,
            delta_t = 0.2,
            mu0 = rep(x = 0, times = k),
            sigma0_l = diag(x = k),
            mu = rep(x = 0, times = k),
            phi = matrix(data = c(-0.5, 0.1, 0, -0.4), nrow = k),
            sigma_l = t(x = chol(x = 0.2 * diag(x = k))),
            nu = rep(x = 0, times = k),
            lambda = diag(x = k),
            theta_l = matrix(data = 0, nrow = k, ncol = k)
          )
        )
        free <- Fit(data = ct, time = "time", ct = TRUE)
        stable <- Fit(data = ct, time = "time", ct = TRUE, stable = TRUE)
        testthat::expect_true(object = all(converged(object = stable)))
        testthat::expect_equal(
          object = stats::coef(object = stable),
          expected = stats::coef(object = free),
          tolerance = 1e-3
        )
        m <- stable$output[[1]]
        beta <- OpenMx::mxEvalByName(name = "beta", model = m, compute = TRUE)
        psi <- OpenMx::mxEvalByName(name = "psi", model = m, compute = TRUE)
        v <- OpenMx::mxEvalByName(name = "beta_v", model = m, compute = TRUE)
        testthat::expect_lt(
          object = max(abs(x = beta %*% v + v %*% t(x = beta) + psi)),
          expected = 1e-8
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "errors"),
      code = {
        testthat::expect_error(
          object = Fit(
            stable = TRUE,
            free = list(
              effects = matrix(data = c(TRUE, TRUE, TRUE, FALSE), nrow = 2)
            ),
            values = list(effects = 0.3 * diag(x = k))
          ),
          regexp = "triangular"
        )
        testthat::expect_error(
          object = Fit(stable = TRUE, lbound = list(effects = -diag(x = k))),
          regexp = "without bounds"
        )
        testthat::expect_error(
          object = Fit(stable = TRUE, method = "ols"),
          regexp = "ml"
        )
        testthat::expect_error(
          object = Fit(stable = NA),
          regexp = "TRUE"
        )
      }
    )
  },
  text = "test-fitVARMxID-stable"
)
