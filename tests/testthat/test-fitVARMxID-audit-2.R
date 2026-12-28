## ---- test-fitVARMxID-audit-2
# One test per fix of the second audit (2026-12-20);
# each fails without its fix.
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::skip_on_cran()
    k <- 2
    observed <- c("y1", "y2")
    set.seed(seed = 42)
    data <- as.data.frame(
      x = simStateSpace::SimSSMVARFixed(
        n = 3,
        time = 60,
        mu0 = rep(x = 0, times = k),
        sigma0_l = diag(x = k),
        alpha = rep(x = 0, times = k),
        beta = matrix(data = c(0.5, 0.1, 0, 0.4), nrow = k),
        psi_l = 0.5 * diag(x = k)
      )
    )
    set.seed(seed = 42)
    data1 <- as.data.frame(
      x = simStateSpace::SimSSMVARFixed(
        n = 3,
        time = 60,
        mu0 = 0,
        sigma0_l = matrix(data = 1),
        alpha = 0,
        beta = matrix(data = 0.5),
        psi_l = matrix(data = 1)
      )
    )
    control <- FitVARMxIDControl(seed = 42, ncores = 1, silent = TRUE)
    Fit <- function(...) {
      args <- list(
        data = data,
        observed = observed,
        id = "id",
        control = control
      )
      dots <- list(...)
      args[names(x = dots)] <- dots
      do.call(what = fitVARMxID::FitVARMxID, args = args)
    }
    Save <- function(...) {
      args <- list(
        data = data1,
        observed = "y1",
        id = "id",
        prefix = "fitvarmx",
        free = list(effects = FALSE),
        control = control
      )
      dots <- list(...)
      args[names(x = dots)] <- dots
      suppressWarnings(
        expr = do.call(what = fitVARMxID::FitVARMxIDSave, args = args)
      )
    }
    Folder <- function() {
      path <- tempfile(pattern = "audit2")
      dir.create(path = path)
      path
    }
    Beta <- function(x) {
      vapply(
        X = x$model,
        FUN = function(m) {
          if (is.null(x = m)) {
            NA_real_
          } else {
            m$beta$values[1, 1]
          }
        },
        FUN.VALUE = numeric(length = 1)
      )
    }
    testthat::test_that(
      desc = paste(text, "A: character ids and a character first column"),
      code = {
        data2 <- data[data$id %in% c(1, 2), ]
        data2$id <- c("a", "b")[data2$id]
        fit <- Fit(data = data2)
        testthat::expect_identical(
          object = fit$converged,
          expected = c(a = TRUE, b = TRUE)
        )
        data2 <- cbind(
          note = "x",
          data[data$id %in% c(1, 2), ],
          stringsAsFactors = FALSE
        )
        fit <- Fit(data = data2)
        testthat::expect_true(object = all(fit$converged))
      }
    )
    testthat::test_that(
      desc = paste(text, "1: a failed copy of the last id marks it only"),
      code = {
        data2 <- data[data$id %in% c(1, 2), ]
        data2$id <- c("a", "b")[data2$id]
        testthat::local_mocked_bindings(
          .FitVARMxIDModelName = function(id,
                                          ct) {
            if (id == "b") {
              stop("no name")
            }
            paste0("DTVAR_ID", id)
          },
          .package = "fitVARMxID"
        )
        fit <- suppressWarnings(expr = Fit(data = data2))
        testthat::expect_identical(
          object = fit$converged,
          expected = c(a = TRUE, b = FALSE)
        )
        testthat::expect_identical(
          object = fit$diagnostics$reason,
          expected = c(NA, "error")
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "2: a bad value of one id marks that id only"),
      code = {
        fit <- suppressWarnings(
          expr = Fit(
            data = data1[data1$id %in% c(1, 2), ],
            observed = "y1",
            free = list(effects = FALSE),
            values = list(effects = list(0.4, 1.02))
          )
        )
        testthat::expect_identical(
          object = unname(obj = fit$converged),
          expected = c(TRUE, FALSE)
        )
        testthat::expect_identical(
          object = fit$diagnostics$reason,
          expected = c(NA, "error")
        )
        testthat::expect_match(
          object = fit$diagnostics$message[2],
          regexp = "not stationary"
        )
        # the same fixed value for every id stops the call
        testthat::expect_error(
          object = Fit(
            data = data1,
            observed = "y1",
            free = list(effects = FALSE),
            values = list(effects = 1.02)
          ),
          regexp = "not stationary"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "3: the error file of one id is not another fit"),
      code = {
        path <- Folder()
        on.exit(expr = unlink(x = path, recursive = TRUE), add = TRUE)
        data2 <- data1[data1$id %in% c(1, 2), ]
        data2$id <- c("a", "a_error")[data2$id]
        Save(data = data2[data2$id == "a_error", ], path = path)
        Save(data = data2[data2$id == "a", ], path = path)
        testthat::expect_true(
          object = file.exists(file.path(path, "fitvarmx_a_error.Rds"))
        )
        testthat::expect_true(
          object = file.exists(file.path(path, "fitvarmx_a.Rds"))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "4: a save keeps an id with an error; refit by id"),
      code = {
        path <- Folder()
        on.exit(expr = unlink(x = path, recursive = TRUE), add = TRUE)
        fixed <- list(0.2, 1.02, 0.7)
        fit <- Save(path = path, values = list(effects = fixed))
        testthat::expect_identical(
          object = unname(obj = fit$converged),
          expected = c(TRUE, FALSE, TRUE)
        )
        testthat::expect_identical(
          object = fit$diagnostics$reason,
          expected = c(NA, "error", NA)
        )
        again <- Refit(object = fit, id = "3", control = control)
        testthat::expect_equal(
          object = unname(obj = Beta(x = again)),
          expected = c(0.2, NA, 0.7)
        )
        # an error of the call for one id: kept as "error",
        # its file in the folder of the errors
        # the mock keeps the arguments of .FitVARMxID()
        fit_id <- fitVARMxID:::.FitVARMxID
        mock <- fit_id
        body(fun = mock) <- quote(
          expr = {
            if (all(data$id == 2)) {
              stop("an error of id 2")
            }
            do.call(
              what = fit_id,
              args = mget(x = names(x = formals(fun = fit_id)))
            )
          }
        )
        environment(fun = mock) <- environment()
        testthat::local_mocked_bindings(
          .FitVARMxID = mock,
          .package = "fitVARMxID"
        )
        fit <- Save(path = path, values = list(effects = list(0.2, 0.5, 0.7)))
        testthat::expect_identical(
          object = unname(obj = fit$converged),
          expected = c(TRUE, FALSE, TRUE)
        )
        testthat::expect_identical(
          object = fit$diagnostics$message[2],
          expected = "an error of id 2"
        )
        testthat::expect_true(
          object = file.exists(file.path(path, "fitvarmx_error", "2.Rds"))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "6: an NA corrected estimate has an NA SE"),
      code = {
        data2 <- data.frame(
          id = 1,
          time = 1:5,
          y1 = c(0, 1, 2, 3, 3.9)
        )
        fit <- suppressWarnings(
          expr = Fit(
            data = data2,
            observed = "y1",
            method = "ols",
            se = "small",
            bias_correct = TRUE
          )
        )
        testthat::expect_true(
          object = is.na(x = fit[["small"]][["1"]]["beta[1,1]", "beta[1,1]"])
        )
        testthat::expect_false(object = fit$diagnostics$se_small)
      }
    )
    testthat::test_that(
      desc = paste(text, "7: an error of the model SE marks the id only"),
      code = {
        testthat::local_mocked_bindings(
          .FitVARMxIDVCov = function(...) {
            stop("no standard errors")
          },
          .package = "fitVARMxID"
        )
        fit <- suppressWarnings(expr = Fit(se = "small"))
        testthat::expect_true(object = all(fit$converged))
        testthat::expect_identical(
          object = fit$diagnostics$se_small,
          expected = c(FALSE, FALSE, FALSE)
        )
        testthat::expect_true(
          object = all(is.na(x = fit[["small"]][["1"]]))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "8: OLS with no free regression coefficient"),
      code = {
        fit <- Fit(
          data = data.frame(id = 1, time = 1:5, y1 = c(0, 1, 0, 2, 1)),
          observed = "y1",
          method = "ols",
          center = FALSE,
          free = list(intercept = FALSE, effects = FALSE)
        )
        testthat::expect_true(object = fit$converged[[1]])
        testthat::expect_equal(
          object = stats::coef(object = fit)[[1]][["psi[1,1]"]],
          expected = mean(c(1, 0, 2, 1)^2)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "10: `effects` of the wrong shape stop"),
      code = {
        testthat::expect_error(
          object = Fit(
            free = list(effects = FALSE),
            values = list(effects = matrix(data = c(0.1, 0.2), nrow = 1))
          ),
          regexp = "`values\\$effects`"
        )
        testthat::expect_error(
          object = Fit(
            free = list(effects = FALSE),
            values = list(
              effects = list(
                0.5 * diag(x = k),
                matrix(data = c(0.1, 0.2), nrow = 1),
                0.5 * diag(x = k)
              )
            )
          ),
          regexp = "`values\\$effects`"
        )
        testthat::expect_error(
          object = Fit(
            values = list(setpoint = matrix(data = c(0, 0), nrow = 1))
          ),
          regexp = "`values\\$setpoint`"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "11: no stationary start; OLS needs none"),
      code = {
        testthat::expect_error(
          object = Fit(
            free = list(
              effects = matrix(data = c(FALSE, TRUE, FALSE, FALSE), nrow = k)
            ),
            values = list(
              effects = matrix(data = c(1.1, 0, 1, 0), nrow = k)
            )
          ),
          regexp = "no stationary start found"
        )
        fit <- Fit(
          data = data1,
          observed = "y1",
          method = "ols",
          free = list(effects = FALSE),
          values = list(effects = 1.02)
        )
        testthat::expect_true(object = all(fit$converged))
      }
    )
    testthat::test_that(
      desc = paste(text, "12: a fixed drift keeps its value"),
      code = {
        model <- fitVARMxID:::.FitVARMxIDBetaStable(
          beta = fitVARMxID:::.FitVARMxIDBeta(
            k = k,
            statenames = c("eta1", "eta2"),
            beta_fixed = FALSE,
            beta_free = matrix(data = c(FALSE, FALSE, FALSE, TRUE), nrow = k),
            beta_values = diag(x = c(-1e-20, -0.5)),
            beta_lbound = NULL,
            beta_ubound = NULL,
            ct = TRUE,
            stationary = TRUE
          ),
          k = k,
          statenames = c("eta1", "eta2"),
          ct = TRUE,
          psi = diag(x = k)
        )
        value <- OpenMx::mxEval(
          expression = beta,
          model = OpenMx::mxModel(
            model = "m",
            model[names(x = model) != "a_mat"]
          ),
          compute = TRUE
        )
        testthat::expect_identical(object = value[1, 1], expected = -1e-20)
        testthat::expect_equal(object = value[2, 2], expected = -0.5)
      }
    )
    testthat::test_that(
      desc = paste(text, "15: the restart that passes is kept"),
      code = {
        Keep <- function(...) {
          fitVARMxID:::.FitVARMxIDRestartKeep(...)
        }
        # both pass: only a lower -2LL
        testthat::expect_false(
          object = Keep(
            old = 100,
            new = 100 - 5e-7,
            old_ok = TRUE,
            new_ok = TRUE
          )
        )
        testthat::expect_true(
          object = Keep(old = 100, new = 99, old_ok = TRUE, new_ok = TRUE)
        )
        # only the restart passes: an equal or lower -2LL
        testthat::expect_true(
          object = Keep(
            old = 100,
            new = 100 - 5e-7,
            old_ok = FALSE,
            new_ok = TRUE
          )
        )
        testthat::expect_true(
          object = Keep(
            old = 100,
            new = 100 + 5e-7,
            old_ok = FALSE,
            new_ok = TRUE
          )
        )
        testthat::expect_false(
          object = Keep(old = 100, new = 101, old_ok = FALSE, new_ok = TRUE)
        )
        testthat::expect_true(
          object = Keep(old = NA, new = 101, old_ok = FALSE, new_ok = TRUE)
        )
        # a restart that fails is never kept
        testthat::expect_false(
          object = Keep(old = NA, new = 1, old_ok = FALSE, new_ok = FALSE)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "17: ids that print the same stop"),
      code = {
        data2 <- data
        data2$id[data2$id == 2] <- 1 + .Machine$double.eps
        testthat::expect_error(
          object = Fit(data = data2),
          regexp = "print the same: 1\\."
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "18: the near-singular flag does not depend on units"),
      code = {
        data2 <- data[data$id == 1, ]
        data2[observed] <- data2[observed] / 1000
        fit <- Fit(data = data2)
        testthat::expect_true(object = fit$converged[[1]])
        testthat::expect_identical(
          object = fit$diagnostics$var_near_zero,
          expected = NA_character_
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "19: the near-zero warning by block and condition"),
      code = {
        x <- data.frame(
          converged = c(TRUE, TRUE, TRUE, FALSE),
          reason = c(NA, NA, NA, "status"),
          var_at_bound = c(NA, "psi_d_1", NA, NA),
          var_near_zero = c(
            "psi[1,1]",
            "psi[1,1], theta (near singular)",
            "theta (near singular)",
            "psi[1,1]"
          )
        )
        out <- testthat::capture_warnings(
          code = fitVARMxID:::.FitVARMxIDWarn(diagnostics = x)
        )
        testthat::expect_length(object = out, n = 3)
        testthat::expect_match(
          object = out[3],
          regexp = paste0(
            "1 converged ids have a variance estimated near zero ",
            "\\(noise: 1\\); 2 converged ids have a near singular ",
            "covariance matrix \\(an eigenvalue of its correlation matrix ",
            "near zero\\) \\(error: 2\\)"
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "21: the save signature has the optimizer"),
      code = {
        path <- Folder()
        on.exit(expr = unlink(x = path, recursive = TRUE), add = TRUE)
        optimizer <- OpenMx::mxOption(key = "Default optimizer")
        on.exit(
          expr = OpenMx::mxOption(key = "Default optimizer", value = optimizer),
          add = TRUE
        )
        Save(path = path, values = list(effects = 0.5))
        OpenMx::mxOption(
          key = "Default optimizer",
          value = setdiff(x = c("SLSQP", "CSOLNP"), y = optimizer)[1]
        )
        testthat::expect_error(
          object = Save(
            path = path,
            values = list(effects = 0.5),
            overwrite = FALSE
          ),
          regexp = "other data or arguments: 1, 2, 3"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "13: equal variances share the tightest bound"),
      code = {
        Upper <- function(ubound) {
          fit <- suppressWarnings(
            expr = Fit(
              data = data[data$id == 1, ],
              noise = "diag",
              equal = list(noise = TRUE),
              ubound = list(noise = ubound)
            )
          )
          # the bound of the variance, in the units of the data
          bound <- fitVARMxID::Softplus(
            x = c(fit$output[[1]]$psi_d$ubound)
          ) + 1e-8
          bound * unname(obj = fit$scale$observed[1, ])^2
        }
        for (ubound in list(c(NA, 0.1), c(0.1, NA), c(0.2, 0.1))) {
          testthat::expect_equal(
            object = Upper(ubound = ubound),
            expected = c(0.1, 0.1),
            tolerance = 1e-10
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "13: equal bounds that leave no value stop the call"),
      code = {
        testthat::expect_error(
          object = Fit(
            noise = "diag",
            equal = list(noise = TRUE),
            lbound = list(noise = c(0.2, NA)),
            ubound = list(noise = c(NA, 0.1))
          ),
          regexp = "leave no value"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "14: a variance bound at the floor is an error"),
      code = {
        # the floor is 1e-8 in internal units: here a variance is
        # multiplied by 4 (the unit of the data is 0.5)
        for (scale in c(TRUE, FALSE)) {
          floor <- if (scale) {
            1e-8 / 4
          } else {
            1e-8
          }
          control <- FitVARMxIDControl(
            seed = 42,
            ncores = 1,
            silent = TRUE,
            scale = scale
          )
          testthat::expect_error(
            object = Fit(
              ubound = list(noise = c(NA, 0.5 * floor)),
              control = control
            ),
            regexp = "ubound\\$noise.* greater than 1e-8 \\(element 2\\)"
          )
          testthat::expect_error(
            object = Fit(
              error = "diag",
              lbound = list(error = floor),
              control = control
            ),
            regexp = "lbound\\$error.* greater than 1e-8"
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "16: a restart that fails is not kept"),
      code = {
        one <- data1[data1$id == 1, ]
        expected <- Fit(data = one, observed = "y1")
        testthat::local_mocked_bindings(
          .FitVARMxIDCorner = function(fit,
                                       observed) {
            # new values, and a model that cannot run
            fit <- OpenMx::omxSetParameters(
              model = fit,
              labels = "beta_1_1",
              values = 0
            )
            fit@expectation@A <- "missing"
            fit
          },
          .FitVARMxIDRestartKeep = function(...) {
            TRUE
          },
          .package = "fitVARMxID"
        )
        fit <- Fit(data = one, observed = "y1")
        testthat::expect_false(
          object = identical(x = fit$diagnostics$step, y = "restart")
        )
        testthat::expect_identical(
          object = coef(object = fit),
          expected = coef(object = expected)
        )
        testthat::expect_null(
          object = fitVARMxID:::.FitVARMxIDCall(
            x = fit$output[[1]],
            what = function(x) {
              stop("error")
            },
            seed = 42
          )
        )
      }
    )
  },
  text = "test-fitVARMxID-audit-2"
)
