## ---- test-fitVARMxID-deprecated
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    set.seed(seed = 42)
    k <- 2
    observed <- paste0("y", seq_len(length.out = k))
    psi <- matrix(data = c(0.10, 0.02, 0.02, 0.10), nrow = k)
    data <- as.data.frame(
      x = simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 60,
        mu0 = rep(x = 0, times = k),
        sigma0_l = diag(x = k),
        alpha = rep(x = 0, times = k),
        beta = 0.3 * diag(x = k),
        psi_l = t(x = chol(x = psi))
      )
    )
    Fit <- function(...) {
      suppressWarnings(
        expr = FitVARMxID(
          data = data,
          observed = observed,
          id = "id",
          ...
        )
      )
    }
    # same estimates, vcov, and -2LL with the old and the new names
    Golden <- function(old,
                       new) {
      fit_old <- do.call(what = Fit, args = old)
      fit_new <- do.call(what = Fit, args = new)
      testthat::expect_equal(
        object = stats::coef(object = fit_old),
        expected = stats::coef(object = fit_new)
      )
      testthat::expect_equal(
        object = stats::vcov(object = fit_old),
        expected = stats::vcov(object = fit_new)
      )
      Minimum <- function(x) {
        x$output$minimum
      }
      testthat::expect_equal(
        object = lapply(X = fit_old$output, FUN = Minimum),
        expected = lapply(X = fit_new$output, FUN = Minimum)
      )
    }
    testthat::test_that(
      desc = paste(text, "warning names each old argument"),
      code = {
        testthat::expect_warning(
          object = FitVARMxID(
            data = data,
            observed = observed,
            id = "id",
            beta_free = matrix(data = TRUE, nrow = k, ncol = k),
            robust = TRUE,
            seed = 42,
            silent = TRUE
          ),
          regexp = "`beta_free` -> `free$effects`",
          fixed = TRUE
        )
        testthat::expect_warning(
          object = FitVARMxID(
            data = data,
            observed = observed,
            id = "id",
            se = "robust",
            control = FitVARMxIDControl(seed = 42, silent = TRUE)
          ),
          regexp = "deprecated"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "old and new for the same block: error"),
      code = {
        testthat::expect_error(
          object = FitVARMxID(
            data = data,
            observed = observed,
            id = "id",
            beta_free = matrix(data = TRUE, nrow = k, ncol = k),
            free = list(effects = TRUE)
          ),
          regexp = "Old and new arguments"
        )
        testthat::expect_error(
          object = FitVARMxID(
            data = data,
            observed = observed,
            id = "id",
            seed = 42,
            control = FitVARMxIDControl()
          ),
          regexp = "Old and new arguments"
        )
        testthat::expect_error(
          object = FitVARMxID(
            data = data,
            observed = observed,
            id = "id",
            psi_bad = 1
          ),
          regexp = "Unused arguments"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "golden: tuning and robust"),
      code = {
        Golden(
          old = list(robust = TRUE, seed = 42, silent = TRUE, ncores = 1),
          new = list(
            control = FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1)
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "golden: fixed blocks"),
      code = {
        .SkipSlow()
        ctrl <- FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1)
        Golden(
          old = list(
            center = FALSE,
            alpha_fixed = TRUE,
            alpha_values = c(0, 0),
            psi_diag = TRUE,
            control = ctrl
          ),
          new = list(
            center = FALSE,
            noise = "diag",
            free = list(intercept = FALSE),
            values = list(intercept = c(0, 0)),
            control = ctrl
          )
        )
        ldl <- fitVARMxID:::.FitVARMxIDBlocks(
          k = k,
          center = TRUE,
          noise = "full",
          error = "none",
          initial = "stationary",
          free = list(noise = FALSE),
          values = list(noise = psi),
          lbound = list(),
          ubound = list(),
          equal = list()
        )
        Golden(
          old = list(
            psi_fixed = TRUE,
            psi_d_values = ldl$psi_d_values,
            psi_l_values = ldl$psi_l_values,
            beta_free = matrix(data = c(TRUE, FALSE, TRUE, TRUE), nrow = k),
            control = ctrl
          ),
          new = list(
            free = list(
              noise = FALSE,
              effects = matrix(data = c(TRUE, FALSE, TRUE, TRUE), nrow = k)
            ),
            values = list(noise = psi),
            control = ctrl
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "golden: measurement model"),
      code = {
        .SkipSlow()
        ctrl <- FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1)
        ldl <- LDL(x = psi)
        Golden(
          old = list(
            center = FALSE,
            alpha_fixed = TRUE,
            alpha_values = c(0, 0),
            psi_fixed = TRUE,
            psi_d_values = ldl$uc_d,
            psi_l_values = ldl$s_l,
            nu_fixed = FALSE,
            theta_fixed = FALSE,
            theta_diag = FALSE,
            theta_d_values = rep(x = 1, times = k),
            control = ctrl
          ),
          new = list(
            center = FALSE,
            error = "full",
            free = list(
              intercept = FALSE,
              noise = FALSE,
              obs_intercept = TRUE
            ),
            values = list(
              intercept = c(0, 0),
              noise = psi,
              error = diag(x = Softplus(x = 1), nrow = k)
            ),
            control = ctrl
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "golden: continuous time"),
      code = {
        .SkipSlow()
        data_ct <- data
        data_ct$time <- 0.1 * data_ct$time
        effects <- matrix(data = c(TRUE, FALSE, TRUE, TRUE), nrow = k)
        fit_old <- suppressWarnings(
          expr = FitVARMxID(
            data = data_ct,
            observed = observed,
            id = "id",
            time = "time",
            ct = TRUE,
            beta_free = effects,
            seed = 42,
            silent = TRUE,
            ncores = 1
          )
        )
        fit_new <- FitVARMxID(
          data = data_ct,
          observed = observed,
          id = "id",
          time = "time",
          ct = TRUE,
          free = list(effects = effects),
          control = FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1)
        )
        testthat::expect_equal(
          object = stats::coef(object = fit_old),
          expected = stats::coef(object = fit_new)
        )
        testthat::expect_equal(
          object = stats::vcov(object = fit_old),
          expected = stats::vcov(object = fit_new)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "FitVARMxIDSave: old names warn, same fit"),
      code = {
        ctrl <- FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1)
        testthat::expect_warning(
          object = sav <- FitVARMxIDSave(
            data = data,
            observed = observed,
            id = "id",
            path = tempdir(),
            prefix = "deprecated",
            psi_diag = TRUE,
            seed = 42,
            silent = TRUE,
            ncores = 1
          ),
          regexp = "`psi_diag` -> `noise`",
          fixed = TRUE
        )
        fit <- Fit(noise = "diag", control = ctrl)
        testthat::expect_equal(
          object = unname(obj = stats::coef(object = sav)),
          expected = unname(obj = stats::coef(object = fit))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "methods: old switches warn, same result"),
      code = {
        fit <- Fit(
          control = FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1)
        )
        testthat::expect_warning(
          object = old <- stats::coef(object = fit, psi = FALSE),
          regexp = "`psi` -> `noise`",
          fixed = TRUE
        )
        testthat::expect_equal(
          object = old,
          expected = stats::coef(object = fit, noise = FALSE)
        )
        testthat::expect_warning(
          object = old <- stats::vcov(object = fit, beta = FALSE),
          regexp = "`beta` -> `effects`",
          fixed = TRUE
        )
        testthat::expect_equal(
          object = old,
          expected = stats::vcov(object = fit, effects = FALSE)
        )
        testthat::expect_warning(
          object = old <- stats::vcov(object = fit, se = TRUE),
          regexp = "logical `se` -> `sqrt`",
          fixed = TRUE
        )
        testthat::expect_equal(
          object = old,
          expected = stats::vcov(object = fit, sqrt = TRUE)
        )
        testthat::expect_warning(
          object = old <- stats::confint(object = fit, robust = TRUE),
          regexp = "robust SEs dropped",
          fixed = TRUE
        )
        testthat::expect_equal(
          object = old,
          expected = stats::confint(object = fit)
        )
      }
    )
  },
  text = "test-fitVARMxID-deprecated"
)
