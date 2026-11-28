## ---- test-fitVARMxID-build-model-id
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(42)
    k <- 2
    data <- as.data.frame(
      simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 10,
        mu0 = rep(x = 0, times = k),
        sigma0_l = diag(k),
        alpha = rep(x = 0, times = k),
        beta = diag(x = 0.30, nrow = k),
        psi_l = t(chol(0.10 * diag(k)))
      )
    )
    # the defaults of FitVARMxID() for the arguments of the builder
    build_model <- function(...) {
      args <- formals(FitVARMxID)
      args <- args[
        !vapply(
          X = args,
          FUN = function(x) {
            identical(x, quote(expr = ))
          },
          FUN.VALUE = logical(1)
        )
      ]
      args <- lapply(
        X = args,
        FUN = eval
      )
      args <- utils::modifyList(
        x = args,
        val = list(
          data = data,
          observed = paste0("y", seq_len(k)),
          id = "id",
          ...
        )
      )
      do.call(
        what = fitVARMxID:::.FitVARMxIDBuildModelID,
        args = args[
          names(formals(fitVARMxID:::.FitVARMxIDBuildModelID))
        ]
      )
    }
    common <- c(
      "beta_1_1",
      "beta_2_1",
      "beta_1_2",
      "beta_2_2",
      "psi_l_2_1",
      "psi_d_1_1",
      "psi_d_2_1"
    )
    lapply(
      X = list(
        list(
          label = "DT, center = TRUE",
          args = list(),
          mean = c("mu_1_1", "mu_2_1")
        ),
        list(
          label = "DT, center = FALSE",
          args = list(center = FALSE),
          mean = c("alpha_1_1", "alpha_2_1")
        ),
        list(
          label = "CT, center = TRUE",
          args = list(ct = TRUE, time = "time"),
          mean = c("mu_1_1", "mu_2_1")
        )
      ),
      FUN = function(case) {
        testthat::test_that(
          paste(text, case$label),
          {
            model <- do.call(
              what = build_model,
              args = case$args
            )
            testthat::expect_identical(
              names(model),
              c("1", "2")
            )
            testthat::expect_true(
              all(
                vapply(
                  X = model,
                  FUN = inherits,
                  what = "MxModel",
                  FUN.VALUE = logical(1)
                )
              )
            )
            testthat::expect_setequal(
              names(OpenMx::omxGetParameters(model[[1]])),
              c(common, case$mean)
            )
            testthat::expect_identical(
              nrow(model[[2]]$data$observed),
              10L
            )
          }
        )
      }
    )
    testthat::test_that(
      paste(text, "beta"),
      {
        beta <- fitVARMxID:::.FitVARMxIDBeta(
          k = k,
          statenames = paste0("eta", seq_len(k)),
          beta_fixed = FALSE,
          beta_free = NULL,
          beta_values = NULL,
          beta_lbound = NULL,
          beta_ubound = NULL,
          ct = FALSE
        )
        testthat::expect_identical(
          names(beta),
          c("beta", "beta_vec", "a_mat")
        )
        testthat::expect_identical(
          dim(beta$beta$values),
          c(2L, 2L)
        )
        testthat::expect_true(
          all(beta$beta$free)
        )
      }
    )
  },
  text = "test-fitVARMxID-build-model-id"
)
