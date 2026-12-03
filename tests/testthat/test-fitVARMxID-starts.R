## ---- test-fitVARMxID-starts
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(seed = 42)
    k <- 2
    observed <- paste0("y", seq_len(length.out = k))
    beta <- matrix(
      data = c(0.50, 0.20, -0.10, 0.40),
      nrow = k
    )
    psi <- matrix(
      data = c(0.20, 0.05, 0.05, 0.10),
      nrow = k
    )
    mu <- c(1, 2)
    data <- as.data.frame(
      x = simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 1000,
        mu0 = mu,
        sigma0_l = diag(x = k),
        alpha = c((diag(x = k) - beta) %*% mu),
        beta = beta,
        psi_l = t(x = chol(x = psi))
      )
    )
    phi <- matrix(
      data = c(-0.50, 0.20, 0.00, -0.40),
      nrow = k
    )
    data_ct <- as.data.frame(
      x = simStateSpace::SimSSMLinSDEFixed(
        n = 1,
        time = 2000,
        delta_t = 0.2,
        mu0 = c(0, 0),
        sigma0_l = diag(x = k),
        iota = c(0, 0),
        phi = phi,
        sigma_l = t(x = chol(x = 0.20 * diag(x = k))),
        nu = c(0, 0),
        lambda = diag(x = k),
        theta_l = matrix(data = 0, nrow = k, ncol = k)
      )
    )
    y <- data[data$id == 1, observed]
    testthat::test_that(
      desc = paste(text, "DT starts near the truth"),
      code = {
        s <- fitVARMxID:::.FitVARMxIDStartsID(
          y = y,
          time = NULL,
          ct = FALSE,
          theta = FALSE
        )
        testthat::expect_true(
          object = all(abs(x = s$beta - beta) <= 0.15)
        )
        testthat::expect_true(
          object = all(abs(x = s$psi - psi) <= 0.05)
        )
        testthat::expect_true(
          object = all(abs(x = s$mu - mu) <= 0.20)
        )
        testthat::expect_equal(
          object = s$alpha,
          expected = c((diag(x = k) - s$beta) %*% s$mu)
        )
        testthat::expect_null(
          object = s$theta
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "DT starts with measurement error"),
      code = {
        y_me <- y + matrix(
          data = stats::rnorm(n = 2 * nrow(x = y), sd = sqrt(x = 0.10)),
          ncol = k
        )
        s <- fitVARMxID:::.FitVARMxIDStartsID(
          y = y_me,
          time = NULL,
          ct = FALSE,
          theta = TRUE
        )
        testthat::expect_length(
          object = s$theta,
          n = k
        )
        testthat::expect_true(
          object = all(s$theta > 0)
        )
        testthat::expect_true(
          object = max(Mod(z = eigen(x = s$beta)$values)) < 1
        )
        testthat::expect_true(
          object = all(eigen(x = s$psi)$values > 0)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "CT starts near the truth"),
      code = {
        s <- fitVARMxID:::.FitVARMxIDStartsID(
          y = data_ct[, observed],
          time = data_ct$time,
          ct = TRUE,
          theta = FALSE
        )
        testthat::expect_true(
          object = all(abs(x = s$beta - phi) <= 0.25)
        )
        testthat::expect_true(
          object = all(Re(z = eigen(x = s$beta)$values) < 0)
        )
        testthat::expect_equal(
          object = s$alpha,
          expected = -1 * c(s$beta %*% s$mu)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "drift from a transition matrix"),
      code = {
        drift <- fitVARMxID:::.FitVARMxIDStartsDrift(
          beta = diag(x = c(0.5, 0.8)),
          delta_t = 1
        )
        testthat::expect_equal(
          object = diag(x = drift),
          expected = log(x = c(0.5, 0.8))
        )
        # negative eigenvalue: the Euler start
        drift <- fitVARMxID:::.FitVARMxIDStartsDrift(
          beta = diag(x = c(-0.5, 0.5)),
          delta_t = 2
        )
        testthat::expect_true(
          object = all(Re(z = eigen(x = drift)$values) < 0)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "too few pairs"),
      code = {
        y_na <- y[1:10, ]
        y_na[c(2, 4, 6, 8), 1] <- NA
        testthat::expect_null(
          object = fitVARMxID:::.FitVARMxIDStartsID(
            y = y_na,
            time = NULL,
            ct = FALSE,
            theta = FALSE
          )
        )
        testthat::expect_null(
          object = fitVARMxID:::.FitVARMxIDPairs(
            y = y[1, ]
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "floor"),
      code = {
        testthat::expect_null(
          object = fitVARMxID:::.FitVARMxIDFloorPD(
            x = matrix(data = 0, nrow = 2, ncol = 2)
          )
        )
        x <- fitVARMxID:::.FitVARMxIDFloorPD(
          x = matrix(data = c(1, 1, 1, 1), nrow = 2)
        )
        testthat::expect_true(
          object = min(eigen(x = x)$values) > 0
        )
      }
    )
    args <- list(
      data = data,
      observed = observed,
      id = "id",
      time = NULL,
      ct = FALSE,
      center = TRUE,
      mu_fixed = FALSE,
      mu_free = NULL,
      mu_values = NULL,
      mu_lbound = NULL,
      mu_ubound = NULL,
      alpha_fixed = FALSE,
      alpha_free = NULL,
      alpha_values = NULL,
      alpha_lbound = NULL,
      alpha_ubound = NULL,
      beta_fixed = FALSE,
      beta_free = NULL,
      beta_values = NULL,
      beta_lbound = NULL,
      beta_ubound = NULL,
      psi_diag = FALSE,
      psi_fixed = FALSE,
      psi_d_free = NULL,
      psi_d_values = NULL,
      psi_d_lbound = NULL,
      psi_d_ubound = NULL,
      psi_d_equal = FALSE,
      psi_l_free = NULL,
      psi_l_values = NULL,
      theta_fixed = TRUE,
      theta_d_free = NULL,
      theta_d_values = NULL,
      theta_d_lbound = NULL,
      theta_d_ubound = NULL,
      theta_d_equal = FALSE
    )
    testthat::test_that(
      desc = paste(text, "one start per id"),
      code = {
        s <- do.call(
          what = fitVARMxID:::.FitVARMxIDStarts,
          args = args
        )
        testthat::expect_length(
          object = s$beta_values,
          n = 2
        )
        testthat::expect_length(
          object = s$mu_values,
          n = 2
        )
        testthat::expect_null(
          object = s$alpha_values
        )
        testthat::expect_null(
          object = s$theta_d_values
        )
        psi_hat <- fitVARMxID::InvLDL(
          s_l = s$psi_l_values[[1]],
          uc_d = s$psi_d_values[[1]]
        )
        testthat::expect_true(
          object = all(abs(x = psi_hat - psi) <= 0.05)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "user values kept; masked by free"),
      code = {
        beta_free <- matrix(
          data = c(TRUE, FALSE, TRUE, TRUE),
          nrow = k
        )
        s <- do.call(
          what = fitVARMxID:::.FitVARMxIDStarts,
          args = utils::modifyList(
            x = args,
            val = list(
              mu_values = c(5, 5),
              beta_free = beta_free,
              beta_ubound = 0.45,
              psi_d_equal = TRUE
            )
          )
        )
        testthat::expect_identical(
          object = s$mu_values,
          expected = c(5, 5)
        )
        # the fixed element keeps its default value
        testthat::expect_identical(
          object = s$beta_values[[1]][2, 1],
          expected = 0
        )
        testthat::expect_true(
          object = all(s$beta_values[[1]] < 0.45)
        )
        testthat::expect_identical(
          object = s$psi_d_values[[1]][1],
          expected = s$psi_d_values[[1]][2]
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "fixed blocks are not filled"),
      code = {
        s <- do.call(
          what = fitVARMxID:::.FitVARMxIDStarts,
          args = utils::modifyList(
            x = args,
            val = list(
              mu_fixed = TRUE,
              beta_fixed = TRUE,
              psi_fixed = TRUE
            )
          )
        )
        testthat::expect_true(
          object = all(
            vapply(X = s, FUN = is.null, FUN.VALUE = logical(length = 1))
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "mask and clip"),
      code = {
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDStartsMask(
            x = c(3, -3, 1),
            default = c(0, 0, 0),
            free = c(TRUE, TRUE, FALSE),
            lbound = -2,
            ubound = c(2, 2, NA)
          ),
          expected = c(2 - 2e-3, -2 + 2e-3, 0)
        )
      }
    )
  },
  text = "test-fitVARMxID-starts"
)
