## ---- test-fitVARMxID-boundary
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    control <- fitVARMxID:::.FitVARMxIDControl()
    # a CT drift diagonal at its upper bound and one free parameter
    model <- OpenMx::mxModel(
      model = "m",
      OpenMx::mxMatrix(
        type = "Full",
        nrow = 1,
        ncol = 2,
        free = TRUE,
        values = c(-1e-10, 0.5),
        labels = c("beta_1_1", "b"),
        ubound = c(-1e-10, NA),
        name = "A"
      )
    )
    with_output <- function(gradient,
                            code = 0L,
                            fit = 10) {
      out <- model
      out@output <- list(
        status = list(code = code),
        fit = fit,
        gradient = gradient
      )
      out
    }
    testthat::test_that(
      desc = paste(text, "boundary solution"),
      code = {
        testthat::expect_true(
          object = fitVARMxID:::.FitVARMxIDBoundary(
            x = with_output(gradient = c(beta_1_1 = -2.6, b = 1e-6)),
            control = control
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "not a boundary solution"),
      code = {
        # the gradient points into the feasible set
        testthat::expect_false(
          object = fitVARMxID:::.FitVARMxIDBoundary(
            x = with_output(gradient = c(beta_1_1 = 2.6, b = 1e-6)),
            control = control
          )
        )
        # a parameter off its bounds has a large gradient
        testthat::expect_false(
          object = fitVARMxID:::.FitVARMxIDBoundary(
            x = with_output(gradient = c(beta_1_1 = -2.6, b = 0.5)),
            control = control
          )
        )
        # the bound is allowed
        testthat::expect_false(
          object = fitVARMxID:::.FitVARMxIDBoundary(
            x = with_output(gradient = c(beta_1_1 = -2.6, b = 1e-6)),
            control = control,
            allowed_bounds = list(
              lower = character(length = 0),
              upper = "beta_1_1"
            )
          )
        )
        # status not accepted, -2LL not finite, no gradient
        testthat::expect_false(
          object = fitVARMxID:::.FitVARMxIDBoundary(
            x = with_output(
              gradient = c(beta_1_1 = -2.6, b = 1e-6),
              code = 6L
            ),
            control = control
          )
        )
        testthat::expect_false(
          object = fitVARMxID:::.FitVARMxIDBoundary(
            x = with_output(
              gradient = c(beta_1_1 = -2.6, b = 1e-6),
              fit = NA_real_
            ),
            control = control
          )
        )
        testthat::expect_false(
          object = fitVARMxID:::.FitVARMxIDBoundary(
            x = with_output(gradient = NULL),
            control = control
          )
        )
        # no parameter at a bound
        off <- OpenMx::omxSetParameters(
          model = with_output(gradient = c(beta_1_1 = -2.6, b = 1e-6)),
          labels = "beta_1_1",
          values = -0.5
        )
        testthat::expect_false(
          object = fitVARMxID:::.FitVARMxIDBoundary(
            x = off,
            control = control
          )
        )
        # a user bound that relaxing can move (0.5 to 5): rescue runs
        loose <- OpenMx::omxSetParameters(
          model = with_output(gradient = c(beta_1_1 = -2.6, b = 1e-6)),
          labels = "beta_1_1",
          values = 0.5,
          ubound = 0.5
        )
        testthat::expect_false(
          object = fitVARMxID:::.FitVARMxIDBoundary(
            x = loose,
            control = control
          )
        )
        # not a model
        testthat::expect_false(
          object = fitVARMxID:::.FitVARMxIDBoundary(
            x = simpleError(message = "failed"),
            control = control
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "bounds that relaxing cannot move"),
      code = {
        bound_model <- OpenMx::mxModel(
          model = "m",
          OpenMx::mxMatrix(
            type = "Full",
            nrow = 1,
            ncol = 4,
            free = TRUE,
            values = c(-1e-10, 0.5, 0, -0.5),
            labels = c("a", "b", "c", "d"),
            lbound = c(NA, NA, 0, -0.5),
            ubound = c(-1e-10, 0.5, NA, NA),
            name = "A"
          )
        )
        fixed <- function(label,
                          at_lb,
                          ctl = control) {
          fitVARMxID:::.FitVARMxIDBoundFixed(
            x = bound_model,
            label = label,
            at_lb = at_lb,
            control = ctl
          )
        }
        testthat::expect_true(object = fixed(label = "a", at_lb = FALSE))
        testthat::expect_false(object = fixed(label = "b", at_lb = FALSE))
        testthat::expect_true(object = fixed(label = "c", at_lb = TRUE))
        testthat::expect_false(object = fixed(label = "d", at_lb = TRUE))
        ctl <- control
        ctl$relax_exclude <- "b"
        testthat::expect_true(
          object = fixed(label = "b", at_lb = FALSE, ctl = ctl)
        )
        ctl$protect_lb_zero <- FALSE
        # a zero lower bound relaxed: 0 / 10 = 0, still fixed
        testthat::expect_true(
          object = fixed(label = "c", at_lb = TRUE, ctl = ctl)
        )
      }
    )
  },
  text = "test-fitVARMxID-boundary"
)
