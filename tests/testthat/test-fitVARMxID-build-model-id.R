## ---- test-fitVARMxID-build-model-id
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(seed = 42)
    k <- 2
    data <- as.data.frame(
      x = simStateSpace::SimSSMVARFixed(
        n = 2,
        time = 10,
        mu0 = rep(x = 0, times = k),
        sigma0_l = diag(x = k),
        alpha = rep(x = 0, times = k),
        beta = diag(x = 0.30, nrow = k),
        psi_l = t(x = chol(x = 0.10 * diag(x = k)))
      )
    )
    # the defaults of FitVARMxID(), as the internal arguments of the builder
    build_model <- function(center = TRUE,
                            ...) {
      args <- c(
        list(
          data = data,
          observed = paste0("y", seq_len(length.out = k)),
          id = "id",
          time = NULL,
          ct = FALSE,
          center = center
        ),
        fitVARMxID:::.FitVARMxIDBlocks(
          k = k,
          center = center,
          noise = "full",
          error = "none",
          initial = "stationary",
          free = list(),
          values = list(),
          lbound = list(),
          ubound = list(),
          equal = list()
        )
      )
      args$stable <- FALSE
      args$method <- "ml"
      args <- utils::modifyList(
        x = args,
        val = list(...)
      )
      do.call(
        what = fitVARMxID:::.FitVARMxIDBuildModelID,
        args = args[
          intersect(
            x = names(x = formals(fun = fitVARMxID:::.FitVARMxIDBuildModelID)),
            y = names(x = args)
          )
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
          desc = paste(text, case$label),
          code = {
            model <- do.call(
              what = build_model,
              args = case$args
            )
            testthat::expect_identical(
              object = names(x = model),
              expected = c("1", "2")
            )
            testthat::expect_true(
              object = all(
                vapply(
                  X = model,
                  FUN = inherits,
                  what = "MxModel",
                  FUN.VALUE = logical(length = 1)
                )
              )
            )
            testthat::expect_setequal(
              object = names(x = OpenMx::omxGetParameters(model = model[[1]])),
              expected = c(common, case$mean)
            )
            testthat::expect_identical(
              object = nrow(x = model[[2]]$data$observed),
              expected = 10L
            )
          }
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "beta"),
      code = {
        beta <- fitVARMxID:::.FitVARMxIDBeta(
          k = k,
          statenames = paste0("eta", seq_len(length.out = k)),
          beta_fixed = FALSE,
          beta_free = NULL,
          beta_values = NULL,
          beta_lbound = NULL,
          beta_ubound = NULL,
          ct = FALSE
        )
        testthat::expect_identical(
          object = names(x = beta),
          expected = c("beta", "beta_vec", "a_mat")
        )
        testthat::expect_identical(
          object = dim(x = beta$beta$values),
          expected = c(2L, 2L)
        )
        testthat::expect_true(
          object = all(beta$beta$free)
        )
      }
    )
  },
  text = "test-fitVARMxID-build-model-id"
)
