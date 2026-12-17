## ---- test-fitVARMxID-diagnostics
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    NearZero <- function(theta) {
      # the flag of a model with two error variances
      model <- OpenMx::mxModel(
        model = "id",
        OpenMx::mxMatrix(
          type = "Diag",
          nrow = 2,
          ncol = 2,
          free = TRUE,
          values = theta,
          labels = c("theta_d_1", "theta_d_2"),
          name = "theta"
        )
      )
      fitVARMxID:::.FitVARMxIDDiagnostics(
        fit = model,
        ct = FALSE,
        control = fitVARMxID:::.FitVARMxIDControl()
      )$var_near_zero
    }
    testthat::test_that(
      desc = paste(text, "a variance estimated as zero is flagged"),
      code = {
        # the optimizer stops near 2e-6, not at zero
        testthat::expect_identical(
          object = NearZero(theta = c(0.5, 2e-6)),
          expected = "theta[2,2]"
        )
        testthat::expect_identical(
          object = NearZero(theta = c(9e-5, 2e-6)),
          expected = "theta[1,1], theta[2,2]"
        )
        testthat::expect_identical(
          object = NearZero(theta = c(0.5, 2e-4)),
          expected = NA_character_
        )
      }
    )
  },
  text = "test-fitVARMxID-diagnostics"
)
