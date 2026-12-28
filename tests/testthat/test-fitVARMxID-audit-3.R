## ---- test-fitVARMxID-audit-3
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    k <- 2
    observed <- c("y1", "y2")
    beta <- matrix(data = c(0.5, 0.2, -0.1, 0.4), nrow = k)
    Series <- function(id,
                       n,
                       seed) {
      set.seed(seed = seed)
      y <- matrix(data = 0, nrow = n, ncol = k)
      for (t in seq_len(length.out = n)[-1]) {
        y[t, ] <- beta %*% y[t - 1, ] + stats::rnorm(n = k)
      }
      data.frame(
        id = id,
        time = seq_len(length.out = n) - 1,
        y1 = y[, 1],
        y2 = y[, 2],
        stringsAsFactors = FALSE
      )
    }
    Data <- function(ids,
                     n = rep(x = 60, times = length(x = ids))) {
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_along(along.with = ids),
          FUN = function(j) {
            Series(id = ids[j], n = n[j], seed = j)
          }
        )
      )
    }
    control <- FitVARMxIDControl(
      seed = 42,
      tries_explore = 2,
      tries_local = 2,
      max_attempts = 1,
      silent = TRUE
    )
    Fit <- function(data = Data(ids = 1),
                    ...) {
      suppressWarnings(
        expr = FitVARMxID(
          data = data,
          observed = observed,
          id = "id",
          control = control,
          ...
        )
      )
    }
    covariances <- matrix(data = c(1, 0.5, 0.5, 1), nrow = k)

    # E3 ----------------------------------------------------------------------
    testthat::test_that(
      desc = paste(text, "E3: a diagonal block with covariances"),
      code = {
        Blocks <- function(...) {
          args <- list(
            k = k,
            center = TRUE,
            noise = "diag",
            error = "none",
            initial = "stationary",
            free = list(),
            values = list(noise = covariances),
            lbound = list(),
            ubound = list(),
            equal = list()
          )
          args <- utils::modifyList(x = args, val = list(...))
          do.call(what = fitVARMxID:::.FitVARMxIDBlocks, args = args)
        }
        # a free block starts at the variances
        testthat::expect_equal(
          object = fitVARMxID::Softplus(x = Blocks()$psi_d_values),
          expected = c(1, 1)
        )
        testthat::expect_error(
          object = Blocks(free = list(noise = FALSE)),
          regexp = "`values\\$noise` has covariances"
        )
        testthat::expect_error(
          object = Blocks(
            free = list(noise = diag(x = c(TRUE, FALSE)) == 1)
          ),
          regexp = "`values\\$noise` has covariances"
        )
        testthat::expect_error(
          object = Blocks(
            error = "diag",
            free = list(error = FALSE),
            values = list(noise = diag(x = k), error = covariances)
          ),
          regexp = "`values\\$error` has covariances"
        )
        # one value per id
        testthat::expect_error(
          object = Blocks(
            free = list(noise = FALSE),
            values = list(noise = list(diag(x = k), covariances))
          ),
          regexp = "`values\\$noise` has covariances"
        )
        # a full block keeps them
        full <- Blocks(noise = "full", free = list(noise = FALSE))
        testthat::expect_equal(
          object = full$psi_l_values[2, 1],
          expected = 0.5
        )
      }
    )

    # E4 ----------------------------------------------------------------------
    testthat::test_that(
      desc = paste(text, "E4: every id skipped"),
      code = {
        data <- Data(ids = c("a", "b"), n = c(20, 20))
        data$y1 <- 1
        fit <- Fit(data = data)
        testthat::expect_false(object = any(converged(object = fit)))
        parnames <- c(
          "mu[1,1]", "mu[2,1]",
          "beta[1,1]", "beta[2,1]", "beta[1,2]", "beta[2,2]",
          "psi[1,1]", "psi[2,1]", "psi[2,2]"
        )
        testthat::expect_identical(
          object = Parameters(object = fit)$parameter,
          expected = parnames
        )
        coefs <- stats::coef(object = fit, all = TRUE)
        testthat::expect_identical(
          object = coefs$a,
          expected = stats::setNames(
            object = rep(x = NA_real_, times = 9),
            nm = parnames
          )
        )
        testthat::expect_named(object = coefs, expected = c("a", "b"))
        vcovs <- stats::vcov(object = fit, all = TRUE)
        testthat::expect_identical(
          object = dimnames(x = vcovs$b),
          expected = list(parnames, parnames)
        )
        testthat::expect_true(object = all(is.na(x = vcovs$b)))
        ses <- stats::vcov(object = fit, all = TRUE, sqrt = TRUE)
        testthat::expect_named(object = ses$b, expected = parnames)
        ci <- stats::confint(object = fit, all = TRUE)
        testthat::expect_identical(
          object = rownames(x = ci$a),
          expected = parnames
        )
        testthat::expect_true(object = all(is.na(x = ci$a)))
        testthat::expect_error(
          object = stats::coef(object = fit),
          regexp = "No id converged"
        )
        testthat::expect_error(
          object = stats::confint(object = fit),
          regexp = "No id converged"
        )
        testthat::expect_identical(
          object = nrow(x = summary(object = fit)),
          expected = 0L
        )
        testthat::expect_output(
          object = print(x = fit),
          regexp = "a \\(data\\).*no estimates"
        )
        testthat::expect_output(
          object = print(x = fit, means = TRUE),
          regexp = "no estimates"
        )
        testthat::expect_identical(
          object = nrow(x = summary(object = fit, all = TRUE)),
          expected = 18L
        )
      }
    )

    # E5, E6 ------------------------------------------------------------------
    testthat::test_that(
      desc = paste(text, "E5: an empty id"),
      code = {
        testthat::expect_error(
          object = Fit(data = Data(ids = c("", "a")), method = "ols"),
          regexp = "`id` has an empty value"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "E6: ids named like arguments of rbind()"),
      code = {
        ids <- c("A", "deparse.level", "make.row.names", "stringsAsFactors")
        n <- c(31, 40, 50, 60)
        fit <- Fit(data = Data(ids = ids, n = n), method = "ols")
        rows <- match(x = ids, table = fit$diagnostics$id)
        testthat::expect_equal(
          object = fit$diagnostics$n_time[rows],
          expected = n
        )
        testthat::expect_true(object = all(converged(object = fit)))
        testthat::expect_identical(
          object = nrow(x = summary(object = fit)),
          expected = 36L
        )
      }
    )

    # model names -------------------------------------------------------------
    testthat::test_that(
      desc = paste(text, "names: every refused character is replaced"),
      code = {
        refused <- c(
          strsplit(x = "+-!~?:*/^%<>=&|$.[]", split = "")[[1]]
        )
        for (j in refused) {
          name <- fitVARMxID:::.FitVARMxIDModelName(
            id = paste0("a", j, "b"),
            ct = FALSE
          )
          testthat::expect_identical(
            object = name,
            expected = "DTVAR_IDa_b"
          )
        }
        testthat::expect_identical(
          object = fitVARMxID:::.FitVARMxIDModelName(id = 12L, ct = TRUE),
          expected = "CTVAR_ID12"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "names: fits of ids that OpenMx refuses"),
      code = {
        .SkipSlow()
        ids <- c("b.1", "b_1", "site-01", "x[1]")
        fit <- Fit(data = Data(ids = ids))
        plain <- Fit(data = Data(ids = paste0("p", 1:4)))
        testthat::expect_true(object = all(converged(object = fit)))
        testthat::expect_equal(
          object = unname(obj = stats::coef(object = fit)[ids]),
          expected = unname(obj = stats::coef(object = plain)),
          tolerance = 1e-8
        )
        testthat::expect_false(
          object = isTRUE(
            x = all.equal(
              target = stats::coef(object = fit)[["b.1"]],
              current = stats::coef(object = fit)[["b_1"]]
            )
          )
        )
      }
    )

    # P1, P3 ------------------------------------------------------------------
    one_free <- matrix(data = c(TRUE, FALSE, FALSE, TRUE), nrow = k)
    conditions <- list(
      full = list(),
      diag = list(noise = "diag"),
      equal = list(noise = "diag", equal = list(noise = TRUE)),
      partly = list(
        free = list(effects = one_free, noise = one_free),
        values = list(effects = 0.3 * diag(x = k), noise = covariances)
      ),
      fixed = list(
        free = list(noise = FALSE),
        values = list(noise = diag(x = k)),
        center = FALSE
      ),
      error = list(error = "diag"),
      diffuse = list(initial = "diffuse"),
      ct = list(ct = TRUE, time = "time")
    )
    for (condition in names(x = conditions)) {
      testthat::test_that(
        desc = paste(text, "vcov and coef:", condition),
        code = {
          .SkipSlow()
          fit <- do.call(what = Fit, args = conditions[[condition]])
          testthat::expect_true(object = all(converged(object = fit)))
          model <- fit$output[[1]]
          parnames <- fitVARMxID:::.FitVARMxIDParnames(object = fit)
          jac <- fitVARMxID:::.FitVARMxIDJacobian(
            model = model,
            parnames = parnames,
            labels = colnames(x = model$output$vcov)
          )
          # the closed form is used
          testthat::expect_false(object = is.null(x = jac))
          new <- fitVARMxID:::.FitVARMxIDVCov(
            model = model,
            idx = seq_along(along.with = parnames),
            parnames = parnames
          )
          old <- OpenMx::mxSE(
            x = "parameter_vec",
            model = model,
            details = TRUE,
            silent = TRUE
          )$Cov
          se <- sqrt(x = diag(x = old))
          # mxSE() differentiates numerically: off by 2e-4 for a variance
          # estimated at zero, by less than 1e-4 otherwise
          testthat::expect_true(
            object = max(abs(x = (new - old) / outer(X = se, Y = se))) < 1e-3
          )
          testthat::expect_equal(
            object = c(model$algebras$parameter_vec$result),
            expected = c(
              OpenMx::mxEvalByName(
                name = "parameter_vec",
                model = model,
                compute = TRUE
              )
            ),
            tolerance = 1e-12
          )
        }
      )
    }
    testthat::test_that(
      desc = paste(text, "vcov: three variables, a full covariance block"),
      code = {
        # the derivatives against numerical ones, without a fit
        set.seed(seed = 42)
        p <- 3
        labels_d <- paste0("d", 1:p)
        labels_l <- matrix(data = NA_character_, nrow = p, ncol = p)
        labels_l[lower.tri(x = labels_l)] <- paste0("l", 1:3)
        par <- stats::setNames(
          object = stats::rnorm(n = 6),
          nm = c(labels_d, paste0("l", 1:3))
        )
        Sigma <- function(par) {
          l <- diag(x = p)
          l[lower.tri(x = l)] <- par[4:6]
          l %*% diag(x = fitVARMxID::Softplus(x = par[1:3])) %*% t(x = l)
        }
        l <- matrix(data = 0, nrow = p, ncol = p)
        l[lower.tri(x = l)] <- par[4:6]
        model <- OpenMx::mxModel(
          model = "test",
          OpenMx::mxMatrix(
            type = "Full",
            nrow = p,
            ncol = 1,
            free = TRUE,
            values = par[1:3],
            labels = labels_d,
            name = "psi_d"
          ),
          OpenMx::mxMatrix(
            type = "Full",
            nrow = p,
            ncol = p,
            free = lower.tri(x = l),
            values = l,
            labels = labels_l,
            name = "psi_l"
          )
        )
        pos <- which(x = lower.tri(x = l, diag = TRUE), arr.ind = TRUE)
        jac <- fitVARMxID:::.FitVARMxIDJacobian(
          model = model,
          parnames = paste0("psi[", pos[, 1], ",", pos[, 2], "]"),
          labels = names(x = par)
        )
        numeric_jac <- vapply(
          X = seq_along(along.with = par),
          FUN = function(j) {
            step <- replace(x = 0 * par, list = j, values = 1e-6)
            ((Sigma(par = par + step) - Sigma(par = par - step)) / 2e-6)[pos]
          },
          FUN.VALUE = numeric(length = 6)
        )
        testthat::expect_equal(
          object = unname(obj = jac),
          expected = numeric_jac,
          tolerance = 1e-7
        )
        # a parameter that is not in the model: no closed form
        testthat::expect_null(
          object = fitVARMxID:::.FitVARMxIDJacobian(
            model = model,
            parnames = "beta[1,1]",
            labels = names(x = par)
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "vcov: stable = TRUE uses mxSE()"),
      code = {
        .SkipSlow()
        fit <- Fit(stable = TRUE)
        plain <- Fit()
        testthat::expect_equal(
          object = stats::vcov(object = fit)[[1]],
          expected = stats::vcov(object = plain)[[1]],
          tolerance = 1e-3
        )
      }
    )

    # W1, W2, W3 --------------------------------------------------------------
    testthat::test_that(
      desc = paste(text, "W1: messages name the argument"),
      code = {
        data <- Data(ids = 1, n = 20)
        Error <- function(regexp,
                          ...) {
          args <- utils::modifyList(
            x = list(
              data = data,
              observed = observed,
              id = "id",
              method = "ml"
            ),
            val = list(...)
          )
          testthat::expect_error(
            object = do.call(what = FitVARMxID, args = args),
            regexp = regexp
          )
        }
        Error(observed = c("y1", "z"), regexp = "`observed` is not in `data`")
        Error(observed = c("y1", "y1"), regexp = "more than once")
        Error(id = "z", regexp = "`id` is not in `data`: `z`")
        Error(ct = TRUE, time = "z", regexp = "`time` is not in `data`")
        Error(ct = NA, regexp = "`ct` must be")
        Error(ct = "yes", regexp = "`ct` must be")
        Error(center = NA, regexp = "`center` must be")
        Error(equal = list(noise = "yes"), regexp = "`equal\\$noise` must be")
        Error(ubound = list(noise = 1000), regexp = "`ubound\\$noise`")
        Error(ubound = list(noise = 1:3), regexp = "`ubound\\$noise` must be")
        Error(lbound = list(effects = 1:3), regexp = "`lbound\\$effects`")
        Error(free = list(effects = NA), regexp = "`free\\$effects` must be")
        Error(
          free = list(effects = c(TRUE, FALSE, TRUE)),
          regexp = "`free\\$effects` must be"
        )
        Error(control = 42, regexp = "FitVARMxIDControl")
        Error(control = list(seed = 1), regexp = "FitVARMxIDControl")
        text_data <- data
        text_data$y2 <- as.character(x = text_data$y2)
        Error(data = text_data, regexp = "must be numeric: `y2`")
      }
    )
    testthat::test_that(
      desc = paste(text, "W1: confidence level"),
      code = {
        fit <- Fit(method = "ols")
        for (level in list(-0.95, 95, NA, c(0.9, 0.95), "a")) {
          testthat::expect_error(
            object = stats::confint(object = fit, level = level),
            regexp = "`level` must be"
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "W2: means over the ids with estimates"),
      code = {
        data <- Data(ids = c("a", "b", "c"))
        data$y1[data$id == "b"] <- 1
        fit <- Fit(data = data, method = "ols")
        testthat::expect_equal(
          object = summary(object = fit, means = TRUE, all = TRUE)$est,
          expected = summary(object = fit, means = TRUE)$est
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "W3: a fixed diagonal effect needs its value"),
      code = {
        free <- matrix(data = c(FALSE, TRUE, TRUE, TRUE), nrow = k)
        testthat::expect_error(
          object = Fit(free = list(effects = free), method = "ols"),
          regexp = "`free\\$effects` fixes diagonal .*\\[1, 1\\]"
        )
        fit <- Fit(
          free = list(effects = free),
          values = list(effects = matrix(data = 0, nrow = k, ncol = k)),
          method = "ols"
        )
        testthat::expect_true(object = all(converged(object = fit)))
      }
    )
  },
  text = "test-fitVARMxID-audit-3"
)
