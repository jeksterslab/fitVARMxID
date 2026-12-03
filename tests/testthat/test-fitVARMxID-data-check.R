## ---- test-fitVARMxID-data-check
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(seed = 42)
    n_time <- 20
    data <- data.frame(
      id = rep(x = 1:5, each = n_time),
      time = rep(x = seq_len(length.out = n_time), times = 5),
      y1 = stats::rnorm(n = 5 * n_time),
      y2 = stats::rnorm(n = 5 * n_time)
    )
    # id 2: a constant variable; id 3: 3 complete time points;
    # id 4: a duplicated time; id 5: all missing y2
    data$y1[data$id == 2] <- 1
    data[data$id == 3, c("y1", "y2")][4:n_time, ] <- NA
    data$time[data$id == 4][2] <- 1
    data$y2[data$id == 5] <- NA
    testthat::test_that(
      desc = paste(text, "discrete time"),
      code = {
        out <- fitVARMxID:::.CheckFitVARMxIDData(
          data = data,
          observed = c("y1", "y2"),
          id = "id",
          time = "time",
          ct = FALSE
        )
        testthat::expect_identical(object = out$id, expected = 1:5)
        testthat::expect_true(object = is.na(x = out$message[1]))
        testthat::expect_true(object = is.na(x = out$message[4]))
        testthat::expect_match(object = out$message[2], regexp = "constant")
        testthat::expect_match(object = out$message[3], regexp = "complete")
        testthat::expect_match(object = out$message[5], regexp = "all-missing")
        testthat::expect_identical(
          object = out$n_complete[1:3],
          expected = c(20L, 20L, 3L)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "continuous time"),
      code = {
        out <- fitVARMxID:::.CheckFitVARMxIDData(
          data = data,
          observed = c("y1", "y2"),
          id = "id",
          time = "time",
          ct = TRUE
        )
        testthat::expect_match(object = out$message[4], regexp = "time")
      }
    )
    testthat::test_that(
      desc = paste(text, "skipped ids in the fit"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_warning(
          object = fit <- FitVARMxID(
            data = data,
            observed = c("y1", "y2"),
            id = "id",
            control = FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1)
          ),
          regexp = "data: 3"
        )
        testthat::expect_identical(
          object = names(x = fit$converged),
          expected = as.character(x = 1:5)
        )
        testthat::expect_identical(
          object = fit$diagnostics$reason[c(2, 3, 5)],
          expected = rep(x = "data", times = 3)
        )
        testthat::expect_null(object = fit$output[["2"]])
        coefs <- stats::coef(object = fit, all = TRUE)
        testthat::expect_length(object = coefs, n = 5)
        testthat::expect_true(object = all(is.na(x = coefs[["3"]])))
      }
    )
  },
  text = "test-fitVARMxID-data-check"
)
