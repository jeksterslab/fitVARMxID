## ---- test-fitVARMxID-fitvarmxid-failed-id
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::skip_on_cran()
    set.seed(seed = 42)
    k <- 2
    sim <- simStateSpace::SimSSMVARFixed(
      n = 3,
      time = 100,
      mu0 = rep(x = 0, times = k),
      sigma0_l = diag(x = k),
      alpha = rep(x = 0, times = k),
      beta = diag(x = 0.30, nrow = k),
      psi_l = t(x = chol(x = 0.10 * diag(x = k)))
    )
    data <- as.data.frame(x = sim)
    # force id 2 to fail: a series on a scale the model cannot fit
    data[data$id == 2, "y1"] <- 1e200 * data[data$id == 2, "y1"]
    args <- list(
      observed = paste0("y", seq_len(length.out = k)),
      id = "id",
      control = FitVARMxIDControl(
        seed = 42,
        tries_explore = 5,
        tries_local = 5,
        max_attempts = 2,
        silent = TRUE
      )
    )
    # the expected warnings for the id made to fail;
    # any other warning is not muffled
    muffle_expected <- function(expr) {
      withCallingHandlers(
        expr = expr,
        warning = function(w) {
          expected <- grepl(
            pattern = paste(
              "Starting values are not feasible",
              "Rescue did not meet criteria",
              "ids did not converge or were skipped",
              sep = "|"
            ),
            x = conditionMessage(c = w)
          )
          if (expected) {
            invokeRestart(r = "muffleWarning")
          }
        }
      )
    }
    fit <- muffle_expected(
      do.call(
        what = FitVARMxID,
        args = c(
          list(data = data),
          args
        )
      )
    )
    fit_without <- muffle_expected(
      do.call(
        what = FitVARMxID,
        args = c(
          list(data = data[data$id != 2, ]),
          args
        )
      )
    )
    testthat::test_that(
      desc = paste(text, "converged"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_identical(
          object = unname(obj = converged(object = fit)),
          expected = c(TRUE, FALSE, TRUE)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "other ids do not depend on the failed id"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_equal(
          object = unname(obj = stats::coef(object = fit)),
          expected = unname(obj = stats::coef(object = fit_without))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "vcov paired by id"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_equal(
          object = unname(obj = stats::vcov(object = fit)),
          expected = unname(obj = stats::vcov(object = fit_without))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "all = TRUE: every id, NA for the failed one"),
      code = {
        testthat::skip_on_cran()
        coefs <- stats::coef(object = fit, all = TRUE)
        testthat::expect_identical(
          object = names(x = coefs),
          expected = names(x = fit$output)
        )
        testthat::expect_true(
          object = all(is.na(x = coefs[[2]]))
        )
        testthat::expect_identical(
          object = names(x = coefs[[2]]),
          expected = names(x = coefs[[1]])
        )
        testthat::expect_equal(
          object = coefs[c(1, 3)],
          expected = stats::coef(object = fit),
          ignore_attr = TRUE
        )
        vcovs <- stats::vcov(object = fit, all = TRUE)
        testthat::expect_identical(
          object = dim(x = vcovs[[2]]),
          expected = dim(x = vcovs[[1]])
        )
        testthat::expect_true(
          object = all(is.na(x = vcovs[[2]]))
        )
        testthat::expect_length(
          object = stats::confint(object = fit, all = TRUE),
          n = 3
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "no id converged"),
      code = {
        testthat::skip_on_cran()
        fit_none <- fit
        fit_none$converged[] <- FALSE
        testthat::expect_error(
          object = stats::coef(object = fit_none),
          regexp = "No id converged"
        )
        testthat::expect_error(
          object = stats::vcov(object = fit_none),
          regexp = "No id converged"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "ncores = 2"),
      code = {
        testthat::skip_on_cran()
        testthat::skip_on_os(os = "windows")
        fit_2 <- muffle_expected(
          do.call(
            what = FitVARMxID,
            args = c(
              list(
                data = data
              ),
              utils::modifyList(
                x = args,
                val = list(
                  control = FitVARMxIDControl(
                    seed = 42,
                    tries_explore = 5,
                    tries_local = 5,
                    max_attempts = 2,
                    silent = TRUE,
                    ncores = 2
                  )
                )
              )
            )
          )
        )
        testthat::expect_identical(
          object = converged(object = fit_2),
          expected = converged(object = fit)
        )
        testthat::expect_equal(
          object = stats::coef(object = fit_2),
          expected = stats::coef(object = fit)
        )
        testthat::expect_equal(
          object = stats::vcov(object = fit_2, ncores = 2),
          expected = stats::vcov(object = fit)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "diagnostics"),
      code = {
        testthat::skip_on_cran()
        diag_fit <- converged(object = fit, details = TRUE)
        testthat::expect_identical(
          object = diag_fit,
          expected = fit$diagnostics
        )
        testthat::expect_identical(
          object = diag_fit$converged,
          expected = c(TRUE, FALSE, TRUE)
        )
        testthat::expect_true(
          object = all(is.na(x = diag_fit$reason[c(1, 3)]))
        )
        testthat::expect_false(
          object = is.na(x = diag_fit$reason[2])
        )
        testthat::expect_true(
          object = all(
            c(
              "id", "k", "n_time", "n_complete", "status_code", "minus2ll",
              "max_abs_grad", "hessian_pd", "vcov_eigen_ratio", "admissible",
              "at_bounds", "var_at_bound", "var_near_zero", "psi_eigen_min",
              "theta_eigen_min", "stationary", "step", "criterion",
              "boundary", "seconds", "reason", "message", "converged"
            ) %in% names(x = diag_fit)
          )
        )
        testthat::expect_true(
          object = all(diag_fit$stationary[c(1, 3)])
        )
        testthat::expect_warning(
          object = FitVARMxID(
            data = data,
            observed = args$observed,
            id = "id",
            control = args$control
          ),
          regexp = "1 of 3 ids did not converge"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "Refit"),
      code = {
        testthat::skip_on_cran()
        refit <- muffle_expected(
          Refit(
            object = fit,
            id = 2,
            control = FitVARMxIDControl(
              seed = 1,
              tries_explore = 2,
              tries_local = 2,
              max_attempts = 1,
              silent = TRUE
            )
          )
        )
        testthat::expect_identical(
          object = names(x = refit$converged),
          expected = names(x = fit$converged)
        )
        testthat::expect_identical(
          object = refit$output[c(1, 3)],
          expected = fit$output[c(1, 3)]
        )
        testthat::expect_identical(
          object = refit$refit[[1]]$id,
          expected = "2"
        )
        testthat::expect_error(
          object = Refit(object = fit, id = 2, psi_diag = TRUE)
        )
        testthat::expect_error(
          object = Refit(object = fit, id = 99),
          regexp = "Ids not in"
        )
      }
    )
  },
  text = "test-fitVARMxID-fitvarmxid-failed-id"
)
