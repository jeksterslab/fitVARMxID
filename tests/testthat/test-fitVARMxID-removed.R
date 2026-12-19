## ---- test-fitVARMxID-removed
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    # no fit is needed: an old name is an error before the fit
    data <- data.frame(
      id = 1,
      y1 = c(1, 2, 3),
      y2 = c(3, 1, 2)
    )
    Fit <- function(...) {
      FitVARMxID(
        data = data,
        observed = c("y1", "y2"),
        id = "id",
        ...
      )
    }
    Save <- function(...) {
      FitVARMxIDSave(
        data = data,
        observed = c("y1", "y2"),
        id = "id",
        path = tempdir(),
        prefix = "removed",
        ...
      )
    }
    testthat::test_that(
      desc = paste(text, "replacement of each old argument"),
      code = {
        removed <- fitVARMxID:::.FitVARMxIDRemoved()
        expected <- c(
          beta_free = "`free$effects`",
          beta_fixed = "`free$effects`",
          alpha_values = "`values$intercept`",
          mu_lbound = "`lbound$setpoint`",
          nu_ubound = "`ubound$obs_intercept`",
          psi_d_values = "`values$noise`",
          theta_d_equal = "`equal$error`",
          psi_diag = "`noise`",
          theta_fixed = "`error`",
          mu0_fixed = "`initial`",
          sigma0_func = "`initial`",
          sigma0_l_values = "`values$init_cov`",
          robust = "`se`",
          seed = "`control = FitVARMxIDControl(seed)`"
        )
        testthat::expect_identical(
          object = removed[names(x = expected)],
          expected = expected
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "FitVARMxID and FitVARMxIDSave: errors"),
      code = {
        removed <- fitVARMxID:::.FitVARMxIDRemoved()
        for (fun in list(Fit, Save)) {
          for (old in names(x = removed)) {
            testthat::expect_error(
              object = do.call(
                what = fun,
                args = stats::setNames(object = list(1), nm = old)
              ),
              regexp = paste0(
                "`",
                old,
                "` was removed in fitVARMxID 1.1.0: use ",
                removed[[old]]
              ),
              fixed = TRUE
            )
          }
          testthat::expect_error(
            object = fun(se = "robust"),
            regexp = "was removed in fitVARMxID 1.1.0"
          )
          testthat::expect_error(
            object = fun(psi_bad = 1),
            regexp = "Unused arguments: `psi_bad`"
          )
        }
        testthat::expect_error(
          object = Fit(beta_free = TRUE, seed = 1),
          regexp = "`beta_free` was removed.*\n`seed` was removed"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "methods: errors"),
      code = {
        testthat::skip_on_cran()
        set.seed(seed = 42)
        data <- data.frame(
          id = 1,
          y1 = stats::rnorm(n = 50),
          y2 = stats::rnorm(n = 50)
        )
        fit <- FitVARMxID(
          data = data,
          observed = c("y1", "y2"),
          id = "id",
          method = "ols"
        )
        old <- c(
          mu = "setpoint",
          alpha = "intercept",
          beta = "effects",
          nu = "obs_intercept",
          psi = "noise",
          theta = "error",
          robust = "se"
        )
        funs <- list(
          stats::coef,
          stats::vcov,
          stats::confint,
          summary,
          print,
          plot
        )
        for (fun in funs) {
          for (name in names(x = old)) {
            testthat::expect_error(
              object = do.call(
                what = fun,
                args = c(
                  list(fit),
                  stats::setNames(object = list(FALSE), nm = name)
                )
              ),
              regexp = paste0(
                "`",
                name,
                "` was removed in fitVARMxID 1.1.0: use `",
                old[[name]],
                "`."
              ),
              fixed = TRUE
            )
          }
          testthat::expect_error(
            object = fun(fit, other = 1),
            regexp = "Unused arguments: `other`"
          )
        }
        for (fun in list(stats::vcov, stats::confint, plot)) {
          testthat::expect_error(
            object = fun(fit, se = TRUE),
            regexp = "use `sqrt`"
          )
          testthat::expect_error(
            object = fun(fit, se = "robust"),
            regexp = "was removed in fitVARMxID 1.1.0"
          )
        }
      }
    )
  },
  text = "test-fitVARMxID-removed"
)
