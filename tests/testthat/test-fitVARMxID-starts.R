## ---- test-fitVARMxID-starts
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(42)
    k <- 2
    observed <- paste0("y", seq_len(k))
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
      simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 1000,
        mu0 = mu,
        sigma0_l = diag(k),
        alpha = c((diag(k) - beta) %*% mu),
        beta = beta,
        psi_l = t(chol(psi))
      )
    )
    phi <- matrix(
      data = c(-0.50, 0.20, 0.00, -0.40),
      nrow = k
    )
    data_ct <- as.data.frame(
      simStateSpace::SimSSMLinSDEFixed(
        n = 1,
        time = 2000,
        delta_t = 0.2,
        mu0 = c(0, 0),
        sigma0_l = diag(k),
        iota = c(0, 0),
        phi = phi,
        sigma_l = t(chol(0.20 * diag(k))),
        nu = c(0, 0),
        lambda = diag(k),
        theta_l = matrix(data = 0, nrow = k, ncol = k)
      )
    )
    y <- data[data$id == 1, observed]
    testthat::test_that(
      paste(text, "DT starts near the truth"),
      {
        s <- fitVARMxID:::.FitVARMxIDStartsID(
          y = y,
          time = NULL,
          ct = FALSE,
          theta = FALSE
        )
        testthat::expect_true(
          all(abs(s$beta - beta) <= 0.15)
        )
        testthat::expect_true(
          all(abs(s$psi - psi) <= 0.05)
        )
        testthat::expect_true(
          all(abs(s$mu - mu) <= 0.20)
        )
        testthat::expect_equal(
          s$alpha,
          c((diag(k) - s$beta) %*% s$mu)
        )
        testthat::expect_null(
          s$theta
        )
      }
    )
    testthat::test_that(
      paste(text, "DT starts with measurement error"),
      {
        y_me <- y + matrix(
          data = stats::rnorm(n = 2 * nrow(y), sd = sqrt(0.10)),
          ncol = k
        )
        s <- fitVARMxID:::.FitVARMxIDStartsID(
          y = y_me,
          time = NULL,
          ct = FALSE,
          theta = TRUE
        )
        testthat::expect_length(
          s$theta,
          k
        )
        testthat::expect_true(
          all(s$theta > 0)
        )
        testthat::expect_true(
          max(Mod(eigen(s$beta)$values)) < 1
        )
        testthat::expect_true(
          all(eigen(s$psi)$values > 0)
        )
      }
    )
    testthat::test_that(
      paste(text, "CT starts near the truth"),
      {
        s <- fitVARMxID:::.FitVARMxIDStartsID(
          y = data_ct[, observed],
          time = data_ct$time,
          ct = TRUE,
          theta = FALSE
        )
        testthat::expect_true(
          all(abs(s$beta - phi) <= 0.25)
        )
        testthat::expect_true(
          all(Re(eigen(s$beta)$values) < 0)
        )
        testthat::expect_equal(
          s$alpha,
          -1 * c(s$beta %*% s$mu)
        )
      }
    )
    testthat::test_that(
      paste(text, "drift from a transition matrix"),
      {
        drift <- fitVARMxID:::.FitVARMxIDStartsDrift(
          beta = diag(c(0.5, 0.8)),
          delta_t = 1
        )
        testthat::expect_equal(
          diag(drift),
          log(c(0.5, 0.8))
        )
        # negative eigenvalue: the Euler start
        drift <- fitVARMxID:::.FitVARMxIDStartsDrift(
          beta = diag(c(-0.5, 0.5)),
          delta_t = 2
        )
        testthat::expect_true(
          all(Re(eigen(drift)$values) < 0)
        )
      }
    )
    testthat::test_that(
      paste(text, "too few pairs"),
      {
        y_na <- y[1:10, ]
        y_na[c(2, 4, 6, 8), 1] <- NA
        testthat::expect_null(
          fitVARMxID:::.FitVARMxIDStartsID(
            y = y_na,
            time = NULL,
            ct = FALSE,
            theta = FALSE
          )
        )
        testthat::expect_null(
          fitVARMxID:::.FitVARMxIDPairs(
            y = y[1, ]
          )
        )
      }
    )
    testthat::test_that(
      paste(text, "floor"),
      {
        testthat::expect_null(
          fitVARMxID:::.FitVARMxIDFloorPD(
            x = matrix(data = 0, nrow = 2, ncol = 2)
          )
        )
        x <- fitVARMxID:::.FitVARMxIDFloorPD(
          x = matrix(data = c(1, 1, 1, 1), nrow = 2)
        )
        testthat::expect_true(
          min(eigen(x)$values) > 0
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
      paste(text, "one start per id"),
      {
        s <- do.call(
          what = fitVARMxID:::.FitVARMxIDStarts,
          args = args
        )
        testthat::expect_length(
          s$beta_values,
          2
        )
        testthat::expect_length(
          s$mu_values,
          2
        )
        testthat::expect_null(
          s$alpha_values
        )
        testthat::expect_null(
          s$theta_d_values
        )
        psi_hat <- fitVARMxID::InvLDL(
          s_l = s$psi_l_values[[1]],
          uc_d = s$psi_d_values[[1]]
        )
        testthat::expect_true(
          all(abs(psi_hat - psi) <= 0.05)
        )
      }
    )
    testthat::test_that(
      paste(text, "user values kept; masked by free"),
      {
        beta_free <- matrix(
          data = c(TRUE, FALSE, TRUE, TRUE),
          nrow = k
        )
        s <- do.call(
          what = fitVARMxID:::.FitVARMxIDStarts,
          args = utils::modifyList(
            args,
            list(
              mu_values = c(5, 5),
              beta_free = beta_free,
              beta_ubound = 0.45,
              psi_d_equal = TRUE
            )
          )
        )
        testthat::expect_identical(
          s$mu_values,
          c(5, 5)
        )
        # the fixed element keeps its default value
        testthat::expect_identical(
          s$beta_values[[1]][2, 1],
          0
        )
        testthat::expect_true(
          all(s$beta_values[[1]] < 0.45)
        )
        testthat::expect_identical(
          s$psi_d_values[[1]][1],
          s$psi_d_values[[1]][2]
        )
      }
    )
    testthat::test_that(
      paste(text, "fixed blocks are not filled"),
      {
        s <- do.call(
          what = fitVARMxID:::.FitVARMxIDStarts,
          args = utils::modifyList(
            args,
            list(
              mu_fixed = TRUE,
              beta_fixed = TRUE,
              psi_fixed = TRUE
            )
          )
        )
        testthat::expect_true(
          all(vapply(s, is.null, logical(1)))
        )
      }
    )
    testthat::test_that(
      paste(text, "mask and clip"),
      {
        testthat::expect_identical(
          fitVARMxID:::.FitVARMxIDStartsMask(
            x = c(3, -3, 1),
            default = c(0, 0, 0),
            free = c(TRUE, TRUE, FALSE),
            lbound = -2,
            ubound = c(2, 2, NA)
          ),
          c(2 - 2e-3, -2 + 2e-3, 0)
        )
      }
    )
  },
  text = "test-fitVARMxID-starts"
)
