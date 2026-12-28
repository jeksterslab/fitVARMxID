## ---- test-fitVARMxID-fitvarmxid-trigger-ensure-good-hessian
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(seed = 42)
    testthat::skip_on_cran()
    if (identical(x = Sys.getenv(x = "GITHUB_TEST"), y = "true")) {
      ci <- TRUE
      n <- 5
      time <- 1000
      tol <- 0.20
    } else {
      ci <- FALSE
      n <- 2
      time <- 100
      tol <- 0.20
    }
    k <- 2
    alpha <- rep(x = 0, times = k)
    # not symmetric: a transposed `effects` is off by more than 2 * tol
    beta <- matrix(data = c(-0.50, 0.45, 0, 0.50), nrow = k)
    mu <- c(solve(a = diag(x = k) - beta) %*% alpha)
    psi <- 0.10 * diag(x = k)
    psi_l <- t(x = chol(x = psi))
    mu0 <- simStateSpace::SSMMeanEta(
      beta = beta,
      alpha = alpha
    )
    sigma0 <- simStateSpace::SSMCovEta(
      beta = beta,
      psi = psi
    )
    sigma0 <- 0.5 * (sigma0 + t(x = sigma0))
    sigma0_l <- t(x = chol(x = sigma0))
    nu <- rep(x = 0, times = k)
    lambda <- diag(x = k)
    theta <- matrix(data = 0, nrow = k, ncol = k)
    sim <- simStateSpace::SimSSMVARFixed(
      n = n,
      time = time,
      mu0 = mu0,
      sigma0_l = sigma0_l,
      alpha = alpha,
      beta = beta,
      psi_l = psi_l
    )
    data <- as.data.frame(x = sim)
    fit <- FitVARMxID(
      data = data,
      observed = paste0("y", seq_len(length.out = k)),
      id = "id",
      center = TRUE,
      lbound = list(
        effects = matrix(
          data = c(
            -0.50, NA,
            NA, -0.50
          ),
          nrow = 2,
          ncol = 2
        )
      ),
      ubound = list(
        effects = matrix(
          data = c(
            0.50, NA,
            NA, 0.50
          ),
          nrow = 2,
          ncol = 2
        )
      ),
      control = FitVARMxIDControl(seed = 42)
    )
    # the bound decision: bounds far inside the estimates of id 1
    # (true effects -0.5 and 0.5), so the hit does not depend on the
    # sample; the saved fits in a folder of their own
    path <- tempfile(pattern = "bounds")
    dir.create(path = path)
    on.exit(expr = unlink(x = path, recursive = TRUE), add = TRUE)
    tight <- list(
      lbound = list(
        effects = matrix(data = c(-0.2, NA, NA, NA), nrow = 2, ncol = 2)
      ),
      ubound = list(
        effects = matrix(data = c(NA, NA, NA, 0.2), nrow = 2, ncol = 2)
      )
    )
    Bound <- function(what,
                      ...) {
      suppressWarnings(
        expr = do.call(
          what = what,
          args = c(
            list(
              data = data[data$id == 1, ],
              observed = paste0("y", seq_len(length.out = k)),
              id = "id",
              center = TRUE,
              lbound = tight$lbound,
              ubound = tight$ubound
            ),
            list(...)
          )
        )
      )
    }
    bound_fit <- Bound(
      what = FitVARMxID,
      control = FitVARMxIDControl(seed = 42, silent = TRUE)
    )
    bound_sav <- Bound(
      what = FitVARMxIDSave,
      path = path,
      control = FitVARMxIDControl(seed = 42, silent = TRUE)
    )
    testthat::test_that(
      desc = paste(text, "converged"),
      code = {
        testthat::skip_on_cran()
        # an id at a bound of the user on `effects` did not converge,
        # and its bounds are unchanged
        for (x in list(bound_fit, bound_sav)) {
          m <- x$output[[1]]
          at <- strsplit(x = x$diagnostics$at_bounds, split = ", ")[[1]]
          testthat::expect_true(
            object = all(
              c(m$beta$labels[1, 1], m$beta$labels[2, 2]) %in% at
            )
          )
          testthat::expect_equal(
            object = c(m$beta$values[1, 1], m$beta$values[2, 2]),
            expected = c(-0.2, 0.2),
            tolerance = 1e-4
          )
          testthat::expect_false(object = x$converged[[1]])
          testthat::expect_identical(
            object = x$diagnostics$reason,
            expected = "bounds"
          )
          testthat::expect_identical(
            object = c(m$beta$lbound[1, 1], m$beta$ubound[2, 2]),
            expected = c(-0.2, 0.2)
          )
        }
      }
    )
    mu0_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "mu0",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    sigma0_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "sigma0",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    mu_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "mu",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    alpha_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "alpha",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    beta_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "beta",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    psi_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "psi",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    nu_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "nu",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    lambda_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "lambda",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    theta_hat <- colMeans(
      x = do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(i) {
            .EvalUnits(
              name = "theta",
              fit = fit,
              i = i
            )
          }
        )
      )
    )
    testthat::test_that(
      desc = paste(text, "mu"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                mu
              ) - c(
                mu_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "alpha"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                alpha
              ) - c(
                alpha_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "beta"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                beta
              ) - c(
                beta_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "psi"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                psi
              ) - c(
                psi_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "nu"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                nu
              ) - c(
                nu_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "lambda"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                lambda
              ) - c(
                lambda_hat
              )
            ) <= tol
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "theta"),
      code = {
        testthat::skip_on_cran()
        testthat::expect_true(
          object = all(
            abs(
              x = c(
                theta
              ) - c(
                theta_hat
              )
            ) <= tol
          )
        )
      }
    )
  },
  text = "test-fitVARMxID-fitvarmxid-trigger-ensure-good-hessian"
)
