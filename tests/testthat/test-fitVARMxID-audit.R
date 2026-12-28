## ---- test-fitVARMxID-audit
# One test per fix of the audit of 2026-12-19; each fails without its fix.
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
    Effects <- function(x) {
      lapply(X = x$model, FUN = function(m) unname(obj = m$beta$values))
    }
    fixed <- list(0.2 * diag(x = k), 0.5 * diag(x = k), 0.7 * diag(x = k))
    testthat::test_that(
      desc = paste(text, "FitVARMxIDSave() uses the values of each id"),
      code = {
        path <- tempfile(pattern = "audit")
        dir.create(path = path)
        on.exit(expr = unlink(x = path, recursive = TRUE), add = TRUE)
        # id 2 is skipped (a constant variable)
        data2 <- data
        data2$y1[data2$id == 2] <- 1
        Save <- function(...) {
          args <- list(
            data = data2,
            observed = observed,
            id = "id",
            path = path,
            free = list(effects = FALSE),
            values = list(effects = fixed),
            method = "ols",
            control = control
          )
          dots <- list(...)
          args[names(x = dots)] <- dots
          suppressWarnings(
            expr = do.call(what = fitVARMxID::FitVARMxIDSave, args = args)
          )
        }
        fit <- Save()
        testthat::expect_equal(
          object = unname(obj = Effects(x = fit)[c(1, 3)]),
          expected = fixed[c(1, 3)]
        )
        # the same call reads the files; other data or arguments stop
        again <- Save(overwrite = FALSE)
        testthat::expect_equal(
          object = stats::coef(object = again),
          expected = stats::coef(object = fit)
        )
        data3 <- data2
        data3$y2[1] <- 5
        testthat::expect_error(
          object = Save(overwrite = FALSE, data = data3),
          regexp = "other data or arguments: 1\\."
        )
        testthat::expect_error(
          object = Save(overwrite = FALSE, noise = "diag"),
          regexp = "other data or arguments: 1, 2, 3"
        )
        data3$id <- paste0("a/", data3$id)
        testthat::expect_error(object = Save(data = data3), regexp = "file")
      }
    )
    testthat::test_that(
      desc = paste(text, "a per-id list needs one element per id"),
      code = {
        testthat::expect_error(
          object = Fit(values = list(effects = fixed[1:2])),
          regexp = "list of 2"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "fixed effects are used as given or stop"),
      code = {
        b <- matrix(data = c(0.995, 0, 0, 0.3), nrow = k)
        Beta <- function(b, ...) {
          fitVARMxID:::.FitVARMxIDBetaValues(
            k = k,
            values = b,
            ...
          )
        }
        testthat::expect_identical(
          object = Beta(
            b = b,
            fixed = TRUE,
            free = NULL,
            ct = FALSE,
            stationary = TRUE
          ),
          expected = b
        )
        b[1, 1] <- 1.02
        testthat::expect_identical(
          object = Beta(
            b = b,
            fixed = TRUE,
            free = NULL,
            ct = FALSE,
            stationary = FALSE
          ),
          expected = b
        )
        testthat::expect_error(
          object = Fit(
            free = list(effects = FALSE),
            values = list(effects = b)
          ),
          regexp = "not stationary"
        )
        testthat::expect_error(
          object = Fit(ct = TRUE, time = "time", free = list(effects = FALSE)),
          regexp = "not stationary"
        )
        # free elements give way, fixed ones do not
        b <- matrix(data = c(0.9, 0.6, 0.6, 0.3), nrow = k)
        free <- matrix(data = c(FALSE, TRUE, TRUE, FALSE), nrow = k)
        out <- Beta(
          b = b,
          fixed = FALSE,
          free = free,
          ct = FALSE,
          stationary = TRUE
        )
        testthat::expect_identical(object = diag(x = out), expected = c(.9, .3))
        testthat::expect_lt(
          object = max(Mod(z = eigen(x = out)$values)),
          expected = 1
        )
        b <- matrix(data = c(-0.5, 2, 2, 0.5), nrow = k)
        free <- matrix(data = c(FALSE, TRUE, TRUE, TRUE), nrow = k)
        out <- Beta(
          b = b,
          fixed = FALSE,
          free = free,
          ct = TRUE,
          stationary = TRUE
        )
        testthat::expect_identical(object = out[1, 1], expected = -0.5)
        testthat::expect_lt(
          object = max(Re(z = eigen(x = out)$values)),
          expected = 0
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "`stable = TRUE` keeps fixed effects"),
      code = {
        for (ct in c(FALSE, TRUE)) {
          values <- if (ct) {
            c(-5e-4, -0.5)
          } else {
            c(0.995, 0.3)
          }
          model <- fitVARMxID:::.FitVARMxIDBetaStable(
            beta = fitVARMxID:::.FitVARMxIDBeta(
              k = k,
              statenames = c("eta1", "eta2"),
              beta_fixed = FALSE,
              beta_free = matrix(data = c(FALSE, FALSE, FALSE, TRUE), nrow = k),
              beta_values = diag(x = values),
              beta_lbound = NULL,
              beta_ubound = NULL,
              ct = ct,
              stationary = TRUE
            ),
            k = k,
            statenames = c("eta1", "eta2"),
            ct = ct,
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
          testthat::expect_equal(
            object = value[1, 1],
            expected = values[1],
            tolerance = 1e-10
          )
        }
        testthat::expect_error(
          object = Fit(stable = TRUE, free = list(noise = FALSE)),
          regexp = "positive definite `noise`"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "`method = \"ols\"` stops for what it cannot use"),
      code = {
        testthat::expect_error(
          object = Fit(method = "ols", ubound = list(effects = 0.1)),
          regexp = "without bounds"
        )
        testthat::expect_error(
          object = Fit(method = "ols", initial = "values"),
          regexp = "first observation"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "`method = \"ols\"` with one variable"),
      code = {
        fit <- Fit(
          observed = "y1",
          method = "ols",
          center = FALSE,
          free = list(intercept = FALSE)
        )
        y <- data$y1[data$id == 1]
        testthat::expect_equal(
          object = stats::coef(object = fit)[["1"]][["beta[1,1]"]],
          expected = sum(y[-1] * y[-60]) / sum(y[-60]^2)
        )
        # the robust matrix is the textbook sandwich
        e <- y[-1] - stats::coef(object = fit)[["1"]][["beta[1,1]"]] * y[-60]
        testthat::expect_equal(
          object = fit$output[["1"]]$vcov_robust["beta[1,1]", "beta[1,1]"],
          expected = sum((y[-60] * e)^2) / sum(y[-60]^2)^2
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "a singular least squares fit marks its id only"),
      code = {
        # four complete pairs for k = 2: one residual degree of freedom
        data2 <- data[!(data$id == 2 & data$time > min(data$time) + 4), ]
        testthat::expect_warning(
          object = fit <- Fit(data = data2, method = "ols"),
          regexp = "1 of 3 ids"
        )
        testthat::expect_identical(
          object = unname(obj = fit$converged),
          expected = c(TRUE, FALSE, TRUE)
        )
        testthat::expect_identical(
          object = fit$diagnostics$reason[2],
          expected = "data"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "a covariance bound can have missing elements"),
      code = {
        out <- fitVARMxID:::.FitVARMxIDVarBounds(
          lbound = c(NA, -3),
          ubound = c(2, NA),
          name = "psi"
        )
        testthat::expect_identical(
          object = out,
          expected = list(lbound = c(-30, -3), ubound = c(2, 100))
        )
        testthat::expect_error(
          object = fitVARMxID:::.FitVARMxIDVarBounds(
            lbound = -800,
            ubound = NULL,
            name = "psi"
          ),
          regexp = "`lbound\\$noise`"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the bounds of the user are not widened"),
      code = {
        fit <- suppressWarnings(
          expr = Fit(
            data = data[data$id == 1, ],
            ubound = list(effects = matrix(c(0.1, NA, NA, NA), nrow = k))
          )
        )
        testthat::expect_false(object = fit$converged[[1]])
        testthat::expect_identical(
          object = fit$diagnostics$reason,
          expected = "bounds"
        )
        testthat::expect_identical(
          object = fit$output[[1]]$beta$ubound[1, 1],
          expected = 0.1
        )
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDUserBounds(
            model = fit$model[[1]],
            lbound = list(beta = NULL, psi_d = c(NA, 1)),
            ubound = list(beta = matrix(c(0.1, NA, NA, NA), nrow = k))
          ),
          expected = c(
            fit$model[[1]]$beta$labels[1, 1],
            fit$model[[1]]$psi_d$labels[2, 1]
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "other kinds of data frames, times, and ids"),
      code = {
        # as a tibble: `[rows, column]` keeps the data frame
        keep <- structure(
          .Data = data,
          class = c("audit_tbl", "data.frame")
        )
        # registered for this test only
        table <- get(x = ".__S3MethodsTable__.", envir = baseenv())
        on.exit(
          expr = suppressWarnings(
            expr = rm(list = "[.audit_tbl", envir = table)
          ),
          add = TRUE
        )
        registerS3method(
          genname = "[",
          class = "audit_tbl",
          method = function(x, i, j, drop = FALSE) {
            out <- as.data.frame(x = unclass(x = x))[i, j, drop = FALSE]
            class(x = out) <- c("audit_tbl", "data.frame")
            out
          },
          envir = baseenv()
        )
        checks <- fitVARMxID:::.CheckFitVARMxIDData(
          data = keep,
          observed = observed,
          id = "id",
          time = "time",
          ct = TRUE
        )
        testthat::expect_true(object = all(is.na(x = checks$message)))
        data2 <- data
        data2$time[2] <- Inf
        data2$y1[data2$id == 2][3] <- Inf
        checks <- fitVARMxID:::.CheckFitVARMxIDData(
          data = data2,
          observed = observed,
          id = "id",
          time = "time",
          ct = TRUE
        )
        testthat::expect_match(object = checks$message[1], regexp = "`time`")
        testthat::expect_match(object = checks$message[2], regexp = "infinite")
        data2 <- data
        data2$id[1:2] <- NA
        testthat::expect_warning(
          object = Fit(data = data2, method = "ols"),
          regexp = "2 rows"
        )
        data2$id <- NA
        testthat::expect_error(
          object = Fit(data = data2, method = "ols"),
          regexp = "No IDs"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "`confint()` uses `parm`; names and ids are kept"),
      code = {
        data2 <- data
        data2$id <- paste0("DTVAR_ID", data2$id)
        fit <- Fit(data = data2, method = "ols")
        all <- stats::confint(object = fit)[[1]]
        testthat::expect_equal(
          object = stats::confint(object = fit, parm = "beta[2,1]")[[1]],
          expected = all["beta[2,1]", , drop = FALSE]
        )
        testthat::expect_equal(
          object = stats::confint(object = fit, parm = 2:3)[[1]],
          expected = all[2:3, ]
        )
        testthat::expect_error(
          object = stats::confint(object = fit, parm = "b"),
          regexp = "`parm` is not"
        )
        testthat::expect_identical(
          object = unique(x = summary(object = fit)$id),
          expected = paste0("DTVAR_ID", 1:3)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "`Parameters()` has the parameters of `coef()`"),
      code = {
        out <- fitVARMxID:::.FitVARMxIDParameters(
          parnames = c("beta[1,1]", "mu0[1,1]", "sigma0[1,1]", "psi[2,1]"),
          observed = observed
        )
        testthat::expect_identical(
          object = out$parameter,
          expected = c("beta[1,1]", "psi[2,1]")
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "`se = \"small\"` is NA where it is not available"),
      code = {
        y <- data[data$id == 1, observed]
        # a single nonmissing pair far away has leverage 1
        y$y1 <- c(rep(x = 0, times = 59), 0) + rep_len(c(1, 2), 60)
        y$y2 <- 0
        y$y2[30] <- 5
        vcov <- diag(x = 7)
        names_par <- c(
          "mu[1,1]", "mu[2,1]", "beta[1,1]", "beta[2,1]", "beta[1,2]",
          "beta[2,2]", "psi[1,1]"
        )
        dimnames(x = vcov) <- list(names_par, names_par)
        out <- fitVARMxID:::.FitVARMxIDSmallID(
          model = list(
            data = list(observed = as.matrix(x = y)),
            nu = list(values = c(0, 0))
          ),
          observed = observed,
          center = TRUE,
          vcov = vcov,
          small = TRUE,
          bias = FALSE
        )
        testthat::expect_true(object = all(is.na(x = out$small[1:6, ])))
        testthat::expect_identical(object = out$small[7, 7], expected = 1)
        # gaps leave id 2 without pairs: one warning and the flag
        data2 <- data
        data2$y1[data2$id == 2 & seq_len(nrow(data2)) %% 2 == 0] <- NA
        testthat::expect_warning(
          object = fit <- Fit(data = data2, se = "small"),
          regexp = "1 converged ids"
        )
        testthat::expect_identical(
          object = fit$diagnostics$se_small,
          expected = c(TRUE, FALSE, TRUE)
        )
        testthat::expect_true(
          object = is.na(x = stats::vcov(object = fit)[[2]]["beta[1,1]", 1])
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "`Refit()` renews the small-sample quantities"),
      code = {
        fit <- Fit(se = "small", bias_correct = TRUE)
        again <- Refit(object = fit, id = c(1, 1), control = control)
        testthat::expect_equal(
          object = stats::coef(object = again),
          expected = stats::coef(object = fit)
        )
        testthat::expect_equal(
          object = stats::vcov(object = again),
          expected = stats::vcov(object = fit)
        )
        # an id that had not converged before the refit
        failed <- fit
        failed$converged[["2"]] <- FALSE
        failed$small <- failed$small[c("1", "3")]
        failed[["bias"]] <- failed[["bias"]][c("1", "3")]
        failed$diagnostics$converged[2] <- FALSE
        failed$diagnostics$bias_corrected[2] <- NA
        # sentinels: the ids that are not refitted keep their quantities
        failed$small[["1"]] <- 2 * failed$small[["1"]]
        failed[["bias"]][["3"]] <- 2 * failed[["bias"]][["3"]]
        again <- Refit(object = failed, control = control)
        testthat::expect_identical(
          object = again$small[["1"]],
          expected = failed$small[["1"]]
        )
        testthat::expect_identical(
          object = again[["bias"]][["3"]],
          expected = failed[["bias"]][["3"]]
        )
        testthat::expect_equal(
          object = again$small[["2"]],
          expected = fit$small[["2"]]
        )
        # the sentinel bias of id 3 changes its corrected `effects`
        testthat::expect_equal(
          object = stats::coef(object = again)[c("1", "2")],
          expected = stats::coef(object = fit)[c("1", "2")]
        )
        testthat::expect_identical(
          object = again$diagnostics$bias_corrected,
          expected = c(TRUE, TRUE, TRUE)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "a variance near zero gives one warning"),
      code = {
        x <- data.frame(
          converged = c(TRUE, TRUE, FALSE),
          reason = c(NA, NA, "status"),
          var_at_bound = NA_character_,
          var_near_zero = c(NA, "psi[1,1]", "psi[1,1]")
        )
        out <- testthat::capture_warnings(
          code = fitVARMxID:::.FitVARMxIDWarn(diagnostics = x)
        )
        testthat::expect_length(object = out, n = 2)
        testthat::expect_match(object = out[1], regexp = "1 of 3")
        testthat::expect_match(
          object = out[2],
          regexp = "1 converged ids have a variance estimated near zero"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "a fit without results has empty diagnostics"),
      code = {
        model <- OpenMx::mxModel(
          model = "m",
          OpenMx::mxMatrix(
            type = "Full",
            nrow = 1,
            ncol = 1,
            free = TRUE,
            values = 1,
            labels = "psi_d_1_1",
            name = "psi_d"
          ),
          OpenMx::mxAlgebraFromString(algString = "psi_d", name = "psi"),
          OpenMx::mxAlgebraFromString(algString = "psi_d", name = "beta")
        )
        out <- fitVARMxID:::.FitVARMxIDDiagnostics(
          fit = model,
          ct = FALSE,
          control = fitVARMxID:::.FitVARMxIDControl()
        )
        testthat::expect_true(object = is.na(x = out$stationary))
      }
    )
    testthat::test_that(
      desc = paste(text, "standard errors of the corrected effects"),
      code = {
        # one variable: bias -(1 + 3 b) / (n + 1), derivative -3 / (n + 1)
        one <- list(beta = matrix(data = 0.4), psi = matrix(data = 2), n = 19)
        testthat::expect_equal(
          object = c(do.call(fitVARMxID:::.FitVARMxIDBiasBeta, args = one)),
          expected = -(1 + 3 * 0.4) / 20
        )
        testthat::expect_equal(
          object = c(do.call(fitVARMxID:::.FitVARMxIDBiasJacobian, args = one)),
          expected = -3 / 20,
          tolerance = 1e-7
        )
        Se <- function(...) {
          stats::vcov(
            object = Fit(
              observed = "y1",
              method = "ols",
              se = "small",
              ...
            ),
            sqrt = TRUE
          )[["1"]]
        }
        # 59 pairs; the setpoint and the noise are not corrected
        testthat::expect_equal(
          object = Se(bias_correct = TRUE) / Se(),
          expected = c("mu[1,1]" = 1, "beta[1,1]" = 1 + 3 / 60, "psi[1,1]" = 1),
          tolerance = 1e-7
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "socket workers give the serial result"),
      code = {
        # the branch for Windows; the workers load the installed package
        testthat::local_mocked_bindings(
          .FitVARMxIDFork = function() {
            FALSE
          },
          .package = "fitVARMxID"
        )
        optimizer <- OpenMx::mxOption(key = "Default optimizer")
        on.exit(
          expr = OpenMx::mxOption(
            key = "Default optimizer",
            value = optimizer
          ),
          add = TRUE
        )
        other <- setdiff(x = c("SLSQP", "CSOLNP"), y = optimizer)[1]
        OpenMx::mxOption(key = "Default optimizer", value = other)
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDApply(
            x = list(a = 1, b = 2),
            fun = function(x) {
              c(
                OpenMx::mxOption(key = "Default optimizer"),
                OpenMx::mxOption(key = "Number of Threads")
              )
            },
            ncores = 2L
          ),
          expected = list(a = c(other, "1"), b = c(other, "1"))
        )
        OpenMx::mxOption(key = "Default optimizer", value = optimizer)
        # from the namespace: sourced copies do not exist on the workers;
        # the socket path needs two cores that this process may use
        testthat::skip_if(
          condition = fitVARMxID:::.FitVARMxIDNCores(ncores = 2, n = 3) < 2,
          message = "fewer than two cores"
        )
        Cores <- function(ncores) {
          fit <- fitVARMxID::FitVARMxID(
            data = data,
            observed = observed,
            id = "id",
            control = fitVARMxID::FitVARMxIDControl(
              seed = 42,
              silent = TRUE,
              ncores = ncores
            )
          )
          list(
            converged = fit$converged,
            coef = stats::coef(object = fit),
            vcov = stats::vcov(object = fit)
          )
        }
        testthat::expect_equal(
          object = Cores(ncores = 2),
          expected = Cores(ncores = 1),
          tolerance = 1e-6
        )
      }
    )
  },
  text = "test-fitVARMxID-audit"
)
