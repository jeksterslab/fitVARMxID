## ---- test-fitVARMxID-fitvarmxid-failed-id
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    if (!identical(Sys.getenv("NOT_CRAN"), "true") && !interactive()) {
      message("CRAN: tests skipped.")
      # nolint start
      return(invisible(NULL))
      # nolint end
    }
    set.seed(42)
    k <- 2
    sim <- simStateSpace::SimSSMVARFixed(
      n = 3,
      time = 100,
      mu0 = rep(x = 0, times = k),
      sigma0_l = diag(k),
      alpha = rep(x = 0, times = k),
      beta = diag(x = 0.30, nrow = k),
      psi_l = t(chol(0.10 * diag(k)))
    )
    data <- as.data.frame(sim)
    # force id 2 to fail: a series on a scale the model cannot fit
    data[data$id == 2, "y1"] <- 1e200 * data[data$id == 2, "y1"]
    args <- list(
      observed = paste0("y", seq_len(k)),
      id = "id",
      robust = TRUE,
      seed = 42,
      tries_explore = 5,
      tries_local = 5,
      max_attempts = 2,
      silent = TRUE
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
              sep = "|"
            ),
            x = conditionMessage(w)
          )
          if (expected) {
            invokeRestart("muffleWarning")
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
      paste(text, "converged"),
      {
        testthat::skip_on_cran()
        testthat::expect_identical(
          unname(converged(fit)),
          c(TRUE, FALSE, TRUE)
        )
      }
    )
    testthat::test_that(
      paste(text, "other ids do not depend on the failed id"),
      {
        testthat::skip_on_cran()
        testthat::expect_equal(
          unname(coef(fit)),
          unname(coef(fit_without))
        )
      }
    )
    testthat::test_that(
      paste(text, "robust vcov paired by id"),
      {
        testthat::skip_on_cran()
        vcov_fit <- vcov(fit, robust = TRUE)
        vcov_without <- vcov(fit_without, robust = TRUE)
        testthat::expect_equal(
          unname(vcov_fit),
          unname(vcov_without)
        )
        for (j in names(vcov_fit)) {
          sandwich <- fitVARMxID:::.RobustSE(
            model = fit$output[[j]]
          )
          testthat::expect_equal(
            fit$robust[[j]]$cov,
            sandwich$cov
          )
        }
      }
    )
    testthat::test_that(
      paste(text, "no id converged"),
      {
        testthat::skip_on_cran()
        fit_none <- fit
        fit_none$converged[] <- FALSE
        testthat::expect_error(
          coef(fit_none),
          "No id converged"
        )
        testthat::expect_error(
          vcov(fit_none),
          "No id converged"
        )
      }
    )
    testthat::test_that(
      paste(text, "ncores = 2"),
      {
        testthat::skip_on_cran()
        testthat::skip_on_os("windows")
        fit_2 <- muffle_expected(
          do.call(
            what = FitVARMxID,
            args = c(
              list(
                data = data,
                ncores = 2
              ),
              args
            )
          )
        )
        testthat::expect_identical(
          converged(fit_2),
          converged(fit)
        )
        testthat::expect_equal(
          coef(fit_2),
          coef(fit)
        )
        testthat::expect_equal(
          vcov(fit_2, robust = TRUE, ncores = 2),
          vcov(fit, robust = TRUE)
        )
      }
    )
  },
  text = "test-fitVARMxID-fitvarmxid-failed-id"
)
