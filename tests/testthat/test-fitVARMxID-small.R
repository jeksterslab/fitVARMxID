## ---- test-fitVARMxID-small
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::skip_on_cran()
    set.seed(seed = 7)
    k <- 2
    observed <- c("y1", "y2")
    beta <- matrix(data = c(0.6, 0.2, 0.1, 0.5), nrow = k)
    data <- as.data.frame(
      x = simStateSpace::SimSSMVARFixed(
        n = 3,
        time = 30,
        mu0 = rep(x = 0, times = k),
        sigma0_l = diag(x = k),
        alpha = rep(x = 0, times = k),
        beta = beta,
        psi_l = t(x = chol(x = 0.1 * diag(x = k)))
      )
    )
    Fit <- function(...) {
      FitVARMxID(
        data = data,
        observed = observed,
        id = "id",
        control = FitVARMxIDControl(seed = 42, silent = TRUE, ncores = 1),
        ...
      )
    }
    model <- Fit()
    small <- Fit(se = "small", bias_correct = TRUE)
    ols <- Fit(method = "ols", se = "small", bias_correct = TRUE)
    # HC3 by hand for id 1, alpha and beta of the regression
    HC3 <- function(y) {
      y1 <- y[-1, , drop = FALSE]
      x <- cbind(1, y[-nrow(x = y), , drop = FALSE])
      xx <- solve(a = crossprod(x = x))
      e <- y1 - x %*% xx %*% crossprod(x = x, y = y1)
      h <- rowSums(x = (x %*% xx) * x)
      vapply(
        X = seq_len(length.out = k),
        FUN = function(i) {
          w <- e[, i] / (1 - h)
          sqrt(x = diag(x = xx %*% crossprod(x = x * w) %*% xx))[-1]
        },
        FUN.VALUE = numeric(length = k)
      )
    }
    testthat::test_that(
      desc = paste(text, "se = small: HC3 of effects"),
      code = {
        y <- as.matrix(x = data[data$id == 1, observed])
        # without the bias correction, which changes these standard errors
        plain <- Fit(method = "ols", se = "small")
        se <- stats::vcov(object = plain, sqrt = TRUE)[[1]]
        # beta[i, j]: equation i, predictor j
        testthat::expect_equal(
          object = unname(obj = se[paste0(
            "beta[",
            c(1, 2, 1, 2),
            ",",
            c(1, 1, 2, 2),
            "]"
          )]),
          expected = c(t(x = HC3(y = y))),
          tolerance = 1e-8
        )
        testthat::expect_equal(
          object = stats::vcov(object = small, se = "model"),
          expected = stats::vcov(object = model)
        )
        testthat::expect_error(
          object = stats::vcov(object = model, se = "small"),
          regexp = "needs a fit"
        )
        # the ids with a corrected `effects` in both fits; the others
        # have NA standard errors of `effects` (bias_corrected FALSE)
        both <- ols$diagnostics$bias_corrected &
          small$diagnostics$bias_corrected
        testthat::expect_equal(
          object = stats::vcov(object = ols, noise = FALSE)[both],
          expected = stats::vcov(object = small, noise = FALSE)[both],
          tolerance = 1e-8
        )
        for (v in stats::vcov(object = ols, noise = FALSE)[!both]) {
          testthat::expect_true(
            object = all(
              is.na(x = v[grepl(pattern = "^beta", x = rownames(x = v)), ])
            )
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "bias_correct"),
      code = {
        raw <- stats::coef(object = model)
        corrected <- stats::coef(object = small)
        beta_names <- grep(
          pattern = "^beta",
          x = names(x = raw[[1]]),
          value = TRUE
        )
        diff <- raw[[1]][beta_names] - corrected[[1]][beta_names]
        testthat::expect_equal(
          object = unname(obj = diff),
          expected = c(small$bias[[1]]),
          tolerance = 1e-8
        )
        # the bias of a positive autoregression is negative
        testthat::expect_true(object = all(diag(x = small$bias[[1]]) < 0))
        testthat::expect_identical(
          object = raw[[1]][!names(x = raw[[1]]) %in% beta_names],
          expected = corrected[[1]][!names(x = raw[[1]]) %in% beta_names]
        )
        testthat::expect_true(
          object = all(converged(object = small, details = TRUE)$bias_corrected)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "unsupported models"),
      code = {
        testthat::expect_error(
          object = Fit(se = "small", error = "diag"),
          regexp = "measurement error"
        )
        testthat::expect_error(
          object = Fit(
            bias_correct = TRUE,
            free = list(effects = diag(x = k) == 1)
          ),
          regexp = "fixed elements"
        )
        testthat::expect_error(
          object = Fit(bias_correct = NA),
          regexp = "TRUE"
        )
      }
    )
  },
  text = "test-fitVARMxID-small"
)
