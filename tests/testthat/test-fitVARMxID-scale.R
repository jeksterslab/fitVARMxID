## ---- test-fitVARMxID-scale
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    k <- 2
    observed <- c("y1", "y2")
    beta <- matrix(data = c(0.5, 0.2, -0.1, 0.4), nrow = k)
    Series <- function(id,
                       n) {
      set.seed(seed = id)
      y <- matrix(data = 0, nrow = n, ncol = k)
      for (t in seq_len(length.out = n)[-1]) {
        y[t, ] <- beta %*% y[t - 1, ] + stats::rnorm(n = k)
      }
      data.frame(
        id = id,
        time = seq_len(length.out = n) - 1,
        y1 = y[, 1] + 1,
        y2 = y[, 2] - 1
      )
    }
    data <- rbind(Series(id = 1, n = 60), Series(id = 2, n = 60))
    data$y1[c(10, 70)] <- NA
    # powers of 2: the internal problem is the same, bit for bit
    s <- c(1024, 1 / 32)
    u <- 4096
    Rescale <- function(data,
                        s,
                        u = 1) {
      data$y1 <- data$y1 * s[1]
      data$y2 <- data$y2 * s[2]
      data$time <- data$time * u
      data
    }
    Control <- function(...) {
      FitVARMxIDControl(
        seed = 42,
        tries_explore = 2,
        tries_local = 2,
        max_attempts = 1,
        silent = TRUE,
        ncores = 1,
        ...
      )
    }
    Fit <- function(data,
                    control = Control(),
                    fun = FitVARMxID,
                    ...) {
      suppressWarnings(
        expr = fun(
          data = data,
          observed = observed,
          id = "id",
          control = control,
          ...
        )
      )
    }
    Factor <- function(names,
                       s,
                       u = 1) {
      # what an estimate is multiplied by after y * s and time * u
      index <- regmatches(
        x = names,
        m = gregexpr(pattern = "[0-9]+(?=[],])", text = names, perl = TRUE)
      )
      out <- vapply(
        X = seq_along(along.with = names),
        FUN = function(m) {
          a <- as.integer(x = index[[m]])
          switch(
            EXPR = sub(pattern = "\\[.*", replacement = "", x = names[m]),
            mu = s[a[1]],
            nu = s[a[1]],
            alpha = s[a[1]] / u,
            beta = s[a[1]] / s[a[2]] / u,
            psi = s[a[1]] * s[a[2]] / u,
            theta = s[a[1]] * s[a[2]]
          )
        },
        FUN.VALUE = numeric(length = 1)
      )
      stats::setNames(object = out, nm = names)
    }
    Equivalent <- function(old,
                           new,
                           s,
                           u = 1,
                           tolerance = 1e-10) {
      # `new`, the fit of the rescaled data, is `old` in other units
      testthat::expect_true(object = all(old$converged))
      testthat::expect_identical(
        object = new$converged,
        expected = old$converged
      )
      for (j in names(x = old$converged)) {
        est <- coef(object = old)[[j]]
        factor <- Factor(names = names(x = est), s = s, u = u)
        testthat::expect_equal(
          object = coef(object = new)[[j]] / factor,
          expected = est,
          tolerance = tolerance
        )
        testthat::expect_equal(
          object = vcov(object = new)[[j]] / outer(X = factor, Y = factor),
          expected = vcov(object = old)[[j]],
          tolerance = tolerance
        )
        seen <- colSums(
          x = !is.na(x = old$args$data[old$args$data$id == j, observed])
        )
        row <- old$diagnostics$id == j
        testthat::expect_equal(
          object = new$diagnostics$minus2ll[row],
          expected = old$diagnostics$minus2ll[row] +
            2 * sum(seen * log(x = s)),
          tolerance = tolerance
        )
      }
    }
    one <- data[data$id == 1, ]

    # on CRAN -----------------------------------------------------------------
    testthat::test_that(
      desc = paste(text, "one id in other units"),
      code = {
        old <- Fit(data = one)
        new <- Fit(data = Rescale(data = one, s = s))
        testthat::expect_identical(object = new$fitting$step, expected = "run")
        Equivalent(old = old, new = new, s = s)
      }
    )
    testthat::test_that(
      desc = paste(text, "the units"),
      code = {
        Units <- function(data,
                          ct = FALSE,
                          equal = list(),
                          on = TRUE) {
          fitVARMxID:::.FitVARMxIDScale(
            data = data,
            observed = observed,
            id = "id",
            time = "time",
            ct = ct,
            equal = equal,
            on = on
          )
        }
        Expected <- function(s,
                             u) {
          # the same units for both ids
          list(
            observed = matrix(
              data = s,
              nrow = 2,
              ncol = k,
              byrow = TRUE,
              dimnames = list(c("1", "2"), observed)
            ),
            time = c("1" = u, "2" = u)
          )
        }
        Fitted <- function(...) {
          Units(...)[c("observed", "time")]
        }
        testthat::expect_identical(
          object = Fitted(data = data, ct = TRUE),
          expected = Expected(s = c(1, 1), u = 1)
        )
        big <- Rescale(data = data, s = s, u = u)
        testthat::expect_identical(
          object = Fitted(data = big, ct = TRUE),
          expected = Expected(s = s, u = u)
        )
        testthat::expect_identical(
          object = Units(data = big)$time,
          expected = c("1" = 1, "2" = 1)
        )
        # switched off: fitted in the units of the data;
        # the units stay, for the default bounds
        off <- Units(data = big, ct = TRUE, on = FALSE)
        testthat::expect_identical(
          object = off[c("observed", "time")],
          expected = Expected(s = c(1, 1), u = 1)
        )
        testthat::expect_identical(
          object = off$unit,
          expected = Expected(s = s, u = u)
        )
        # equal variances: one unit for the variables of an id
        same <- Units(data = big, equal = list(noise = TRUE))$observed
        testthat::expect_identical(object = same[, 1], expected = same[, 2])
        testthat::expect_identical(
          object = Units(data = big, equal = list(noise = FALSE)),
          expected = Units(data = big)
        )
        # each id has its own units, whatever the other ids are
        mixed <- rbind(
          data[data$id == 1, ],
          big[big$id == 2, ]
        )
        both <- Units(data = mixed, ct = TRUE)
        testthat::expect_identical(
          object = both$observed,
          expected = rbind(
            Expected(s = c(1, 1), u = 1)$observed[1, , drop = FALSE],
            Expected(s = s, u = u)$observed[2, , drop = FALSE]
          )
        )
        testthat::expect_identical(
          object = both$time,
          expected = c("1" = 1, "2" = u)
        )
        testthat::expect_identical(object = both$key, expected = 1:2)
        testthat::expect_identical(
          object = Units(data = big)$key,
          expected = c(1L, 1L)
        )
        # the mean of an id does not count; an id that is skipped has
        # the unit 1
        apart <- big
        apart$y1 <- apart$y1 + 1e9 * (apart$id == 2)
        # (the variances are not rounded: equal to the digits a mean
        # of 1e9 leaves)
        exact <- c("observed", "time", "unit", "key")
        testthat::expect_identical(
          object = Units(data = apart)[exact],
          expected = Units(data = big)[exact]
        )
        testthat::expect_equal(
          object = Units(data = apart)$variance,
          expected = Units(data = big)$variance,
          tolerance = 1e-5
        )
        testthat::expect_equal(
          object = unname(obj = Units(data = one)$variance[1, ]),
          expected = c(
            stats::var(x = one$y1, na.rm = TRUE),
            stats::var(x = one$y2, na.rm = TRUE)
          ),
          tolerance = 1e-12
        )
        apart$y1[apart$id == 2] <- Inf
        testthat::expect_identical(
          object = Units(data = apart)$observed,
          expected = rbind(
            Expected(s = s, u = 1)$observed[1, , drop = FALSE],
            Expected(s = c(1, 1), u = 1)$observed[2, , drop = FALSE]
          )
        )
        # no id passes the check
        apart$y1 <- 1
        testthat::expect_identical(
          object = Units(data = apart)$observed,
          expected = Expected(s = c(1, 1), u = 1)$observed
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the switch"),
      code = {
        testthat::expect_true(object = FitVARMxIDControl()$scale)
        for (bad in list(NA, "yes", 1, c(TRUE, FALSE), NULL)) {
          testthat::expect_error(
            object = FitVARMxIDControl(scale = bad),
            regexp = "`scale` must be `TRUE` or `FALSE`"
          )
        }
        # least squares needs no units
        ols <- Fit(data = Rescale(data = one, s = s), method = "ols")
        testthat::expect_identical(
          object = unique(x = unlist(x = ols$scale)),
          expected = 1
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the bounds of the variances"),
      code = {
        Bound <- function(x,
                          which,
                          free_val = NULL) {
          fitVARMxID:::.FitVARMxIDScaleBound(
            x = x,
            variances = c(1e6, 1e-6),
            block = "noise",
            which = which,
            free_val = free_val
          )
        }
        testthat::expect_equal(
          object = Bound(x = c(2e6, NA), which = "ubound"),
          expected = c(2, NA)
        )
        # below the floor of the first variance (0.01): always holds
        testthat::expect_equal(
          object = Bound(x = c(1e-3, 1e-7), which = "lbound"),
          expected = c(NA, 0.1)
        )
        testthat::expect_error(
          object = Bound(x = c(1e-3, NA), which = "ubound"),
          regexp = "`ubound\\$noise` must be greater than 0.01 \\(element 1\\)"
        )
        testthat::expect_error(
          object = Bound(x = c(NA, 1), which = "ubound"),
          regexp = "`ubound\\$noise` must be less than 7e-04 \\(element 2\\)"
        )
        # a fixed variance has no bound
        testthat::expect_silent(
          object = Bound(
            x = c(NA, 1),
            which = "ubound",
            free_val = c(TRUE, FALSE)
          )
        )
      }
    )

    # slow --------------------------------------------------------------------
    testthat::test_that(
      desc = paste(text, "continuous time"),
      code = {
        .SkipSlow()
        for (center in c(TRUE, FALSE)) {
          Ct <- function(data) {
            Fit(data = data, time = "time", ct = TRUE, center = center)
          }
          old <- Ct(data = one)
          Equivalent(
            old = old,
            new = Ct(data = Rescale(data = one, s = s, u = u)),
            s = s,
            u = u
          )
          # not a power of 2
          s_any <- c(1000, 0.003)
          Equivalent(
            old = old,
            new = Ct(data = Rescale(data = one, s = s_any, u = 3600)),
            s = s_any,
            u = 3600,
            tolerance = 1e-4
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "the arguments of the user are converted"),
      code = {
        .SkipSlow()
        cross <- outer(X = s, Y = 1 / s)
        square <- outer(X = s, Y = s)
        noise <- matrix(data = c(1, 0.2, 0.2, 0.8), nrow = k)
        wide <- matrix(data = c(-0.9, NA, -0.8, -0.9), nrow = k)
        pattern <- matrix(data = c(TRUE, FALSE, TRUE, TRUE), nrow = k)
        cases <- list(
          fixed = list(
            old = list(
              free = list(effects = FALSE),
              values = list(effects = beta)
            ),
            new = list(
              free = list(effects = FALSE),
              values = list(effects = beta * cross)
            )
          ),
          noise = list(
            old = list(
              free = list(noise = FALSE),
              values = list(noise = noise, setpoint = c(1, -1))
            ),
            new = list(
              free = list(noise = FALSE),
              values = list(noise = noise * square, setpoint = c(1, -1) * s)
            )
          ),
          bounds = list(
            old = list(
              free = list(effects = pattern),
              lbound = list(effects = wide, noise = c(0.1, NA)),
              ubound = list(effects = 0.95, noise = 9)
            ),
            new = list(
              free = list(effects = pattern),
              lbound = list(effects = wide * cross, noise = c(0.1, NA) * s^2),
              ubound = list(effects = 0.95 * cross, noise = 9 * s^2)
            )
          ),
          per_id = list(
            old = list(
              free = list(effects = FALSE),
              values = list(effects = list(beta, 0.5 * beta))
            ),
            new = list(
              free = list(effects = FALSE),
              values = list(
                effects = list(beta * cross, 0.5 * beta * cross)
              )
            )
          ),
          initial = list(
            old = list(
              initial = "values",
              values = list(init_mean = c(1, 0), init_cov = noise)
            ),
            new = list(
              initial = "values",
              values = list(init_mean = c(1, 0) * s, init_cov = noise * square)
            )
          ),
          intercept = list(
            old = list(center = FALSE),
            new = list(center = FALSE)
          ),
          stable = list(
            old = list(stable = TRUE, noise = "diag"),
            new = list(stable = TRUE, noise = "diag")
          )
        )
        big <- Rescale(data = data, s = s)
        for (name in names(x = cases)) {
          Case <- function(data, args) {
            do.call(what = Fit, args = c(list(data = data), args))
          }
          Equivalent(
            old = Case(data = data, args = cases[[name]]$old),
            new = Case(data = big, args = cases[[name]]$new),
            s = s
          )
        }
        # equal variances: one unit for both variables
        Equal <- function(data) {
          Fit(data = data, noise = "diag", equal = list(noise = TRUE))
        }
        Equivalent(
          old = Equal(data = data),
          new = Equal(data = Rescale(data = data, s = c(1024, 1024))),
          s = c(1024, 1024)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "`initial = \"diffuse\"`: the same fit in any units"),
      code = {
        .SkipSlow()
        # each id has its own start: 1000 times its own variances
        old <- Fit(data = data, initial = "diffuse")
        testthat::expect_true(
          object = all(old$fitting$step == "run")
        )
        Equivalent(
          old = old,
          new = Fit(
            data = Rescale(data = data, s = s),
            initial = "diffuse"
          ),
          s = s
        )
        Equivalent(
          old = old,
          new = Fit(
            data = Rescale(data = data, s = c(1000, 0.03)),
            initial = "diffuse"
          ),
          s = c(1000, 0.03),
          tolerance = 1e-4
        )
        # fitted in the units of the data: the same start
        Equivalent(
          old = old,
          new = Fit(
            data = data,
            initial = "diffuse",
            control = Control(scale = FALSE)
          ),
          s = c(1, 1),
          tolerance = 1e-4
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the fixed defaults are those of the data"),
      code = {
        .SkipSlow()
        # `initial = "diffuse"`: a zero mean and 1000 times the variances
        # of the data of the id, not rounded to the internal units
        big <- Rescale(data = one, s = c(4, 0.5))
        wide <- 1000 * diag(
          x = c(
            stats::var(x = big$y1, na.rm = TRUE),
            stats::var(x = big$y2, na.rm = TRUE)
          )
        )
        testthat::expect_equal(
          object = Fit(data = big, initial = "diffuse")$diagnostics$minus2ll,
          expected = Fit(
            data = big,
            initial = "values",
            values = list(init_mean = c(0, 0), init_cov = wide)
          )$diagnostics$minus2ll,
          tolerance = 1e-8
        )
        # a value fixed without `values` is 1 in the units of the data
        free <- list(noise = diag(x = c(TRUE, FALSE)) == 1)
        testthat::expect_equal(
          object = Fit(
            data = big,
            noise = "diag",
            free = free
          )$diagnostics$minus2ll,
          expected = Fit(
            data = big,
            noise = "diag",
            free = free,
            values = list(noise = diag(x = c(16, 1)))
          )$diagnostics$minus2ll,
          tolerance = 1e-6
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the likelihood in the units of the data"),
      code = {
        .SkipSlow()
        big <- Rescale(data = one, s = c(8, 0.25), u = 16)
        cases <- list(
          dt = list(),
          dt_intercept = list(center = FALSE),
          dt_error = list(error = "diag"),
          ct = list(ct = TRUE, time = "time"),
          ct_intercept = list(ct = TRUE, time = "time", center = FALSE)
        )
        for (name in names(x = cases)) {
          fit <- do.call(
            what = Fit,
            args = c(list(data = big), cases[[name]])
          )
          testthat::expect_true(
            object = all(fit$scale$observed != 1)
          )
          # the model of `scale = FALSE`, not fitted
          args <- list(
            data = big,
            observed = observed,
            id = "id",
            time = NULL,
            ct = FALSE,
            center = TRUE,
            noise = "full",
            error = "none",
            initial = "stationary",
            free = list(),
            values = list(),
            lbound = list(),
            ubound = list(),
            equal = list(),
            stable = FALSE,
            method = "ml",
            start = "default",
            se = "model",
            bias_correct = FALSE,
            control = Control(scale = FALSE),
            dots = list()
          )
          args[names(x = cases[[name]])] <- cases[[name]]
          args <- do.call(
            what = fitVARMxID:::.FitVARMxIDArgs,
            args = args
          )$args
          model <- do.call(
            what = fitVARMxID:::.FitVARMxIDBuildModelID,
            args = args[
              names(x = formals(fun = fitVARMxID:::.FitVARMxIDBuildModelID))
            ]
          )[[1]]
          # its parameters: the reported estimates
          est <- coef(object = fit)[[1]]
          for (block in unique(x = sub("\\[.*", "", x = names(x = est)))) {
            here <- grep(pattern = paste0("^", block, "\\["), x = names(est))
            if (block %in% c("psi", "theta")) {
              sigma <- matrix(data = 0, nrow = k, ncol = k)
              for (m in names(x = est)[here]) {
                at <- as.integer(
                  x = regmatches(
                    x = m,
                    m = gregexpr(pattern = "[0-9]+", text = m)
                  )[[1]]
                )
                sigma[at[1], at[2]] <- sigma[at[2], at[1]] <- est[[m]]
              }
              ldl <- fitVARMxID::LDL(x = sigma)
              d <- paste0(block, "_d")
              l <- paste0(block, "_l")
              model[[d]]$values[] <- fitVARMxID::InvSoftplus(
                x = ldl$d - 1e-8
              )
              if (block == "psi") {
                model[[l]]$values[2, 1] <- ldl$l[2, 1]
              }
            } else {
              model[[block]]$values[] <- est[here]
            }
          }
          run <- OpenMx::mxRun(
            model = model,
            useOptimizer = FALSE,
            silent = TRUE,
            suppressWarnings = TRUE
          )
          testthat::expect_equal(
            object = run$output$fit,
            expected = fit$diagnostics$minus2ll,
            tolerance = 1e-8
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "small-sample quantities"),
      code = {
        .SkipSlow()
        for (center in c(TRUE, FALSE)) {
          Small <- function(data) {
            Fit(
              data = data,
              center = center,
              se = "small",
              bias_correct = TRUE
            )
          }
          Equivalent(
            old = Small(data = data),
            new = Small(data = Rescale(data = data, s = s)),
            s = s
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "refits and saved fits keep the units"),
      code = {
        .SkipSlow()
        big <- Rescale(data = data, s = s)
        # an id on another scale changes the unit of a fit of its own
        big$y1[big$id == 2] <- big$y1[big$id == 2] / 64
        fit <- Fit(data = big)
        again <- Refit(
          object = fit,
          id = 2,
          control = Control(scale = FALSE)
        )
        testthat::expect_identical(object = again$scale, expected = fit$scale)
        testthat::expect_equal(
          object = coef(object = again),
          expected = coef(object = fit),
          tolerance = 1e-10
        )
        path <- tempfile()
        dir.create(path = path)
        on.exit(expr = unlink(x = path, recursive = TRUE), add = TRUE)
        for (overwrite in c(TRUE, FALSE)) {
          saved <- Fit(
            data = big,
            fun = FitVARMxIDSave,
            path = path,
            overwrite = overwrite
          )
          testthat::expect_identical(
            object = saved$scale,
            expected = fit$scale
          )
          testthat::expect_equal(
            object = coef(object = saved),
            expected = coef(object = fit),
            tolerance = 1e-10
          )
          testthat::expect_equal(
            object = saved$diagnostics$minus2ll,
            expected = fit$diagnostics$minus2ll,
            tolerance = 1e-10
          )
        }
        testthat::expect_error(
          object = Fit(
            data = big,
            fun = FitVARMxIDSave,
            path = path,
            overwrite = FALSE,
            control = Control(scale = FALSE)
          ),
          regexp = "other data or arguments"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "near unit scale, nothing changes"),
      code = {
        .SkipSlow()
        on <- Fit(data = data)
        off <- Fit(data = data, control = Control(scale = FALSE))
        testthat::expect_identical(object = off$scale, expected = on$scale)
        testthat::expect_identical(
          object = coef(object = off),
          expected = coef(object = on)
        )
        testthat::expect_identical(
          object = vcov(object = off),
          expected = vcov(object = on)
        )
        testthat::expect_null(object = on$model[[1]]$parameter_scale)
      }
    )
    testthat::test_that(
      desc = paste(text, "the smallest eigenvalue is that of the estimate"),
      code = {
        .SkipSlow()
        fit <- Fit(data = Rescale(data = one, s = c(8, 2)))
        psi <- coef(object = fit)[[1]][
          c("psi[1,1]", "psi[2,1]", "psi[2,1]", "psi[2,2]")
        ]
        testthat::expect_equal(
          object = fit$diagnostics$psi_eigen_min,
          expected = min(eigen(x = matrix(data = psi, nrow = k))$values)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "an id is fitted the same way alone or with others"),
      code = {
        .SkipSlow()
        mixed <- rbind(
          data[data$id == 1, ],
          Rescale(data = data[data$id == 2, ], s = s)
        )
        old <- Fit(data = data)
        new <- Fit(data = mixed)
        alone <- Fit(data = mixed[mixed$id == 2, ])
        testthat::expect_identical(
          object = new$fitting$step,
          expected = c("run", "run")
        )
        testthat::expect_identical(
          object = unname(obj = new$scale$observed),
          expected = unname(obj = rbind(c(1, 1), s))
        )
        for (j in c("1", "2")) {
          # the units of the other id do not matter
          other <- if (j == "1") {
            old
          } else {
            alone
          }
          testthat::expect_identical(
            object = coef(object = new)[[j]],
            expected = coef(object = other)[[j]]
          )
          testthat::expect_identical(
            object = vcov(object = new)[[j]],
            expected = vcov(object = other)[[j]]
          )
          testthat::expect_identical(
            object = new$diagnostics$minus2ll[new$diagnostics$id == j],
            expected = other$diagnostics$minus2ll[other$diagnostics$id == j]
          )
        }
        # id 2 in other units
        est <- coef(object = old)[["2"]]
        testthat::expect_equal(
          object = coef(object = new)[["2"]] /
            Factor(names = names(x = est), s = s),
          expected = est,
          tolerance = 1e-10
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the default upper bound of a variance"),
      code = {
        .SkipSlow()
        wide <- Rescale(data = one, s = c(8, 2))
        on <- Fit(data = wide)
        off <- Fit(data = wide, control = Control(scale = FALSE))
        # 100 times the variance of the variable, in both settings
        testthat::expect_identical(
          object = c(on$model[[1]]$psi_d$ubound),
          expected = c(100, 100)
        )
        testthat::expect_equal(
          object = c(off$model[[1]]$psi_d$ubound),
          expected = fitVARMxID:::.MxHelperInvSoftplus(
            x = 100 * c(8, 2)^2
          )
        )
        testthat::expect_equal(
          object = coef(object = off)[[1]],
          expected = coef(object = on)[[1]],
          tolerance = 1e-4
        )
        # a bound of the user stays, and 700 or more is still an error
        # in the units the id is fitted in
        testthat::expect_error(
          object = Fit(
            data = wide,
            control = Control(scale = FALSE),
            ubound = list(noise = 700)
          ),
          regexp = "less than 700"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "means far from zero (no internal shift)"),
      code = {
        .SkipSlow()
        # mean / SD of about 100: the units do not shift the data, so
        # `center = FALSE` is fitted with a large intercept. It still
        # ends at the estimates of `center = TRUE`, less precisely
        far <- one
        far$y1 <- far$y1 + 100
        far$y2 <- far$y2 + 100
        mean_reverting <- Fit(data = far)
        intercept <- Fit(data = far, center = FALSE)
        testthat::expect_true(object = intercept$converged[[1]])
        testthat::expect_equal(
          object = intercept$diagnostics$minus2ll,
          expected = mean_reverting$diagnostics$minus2ll,
          tolerance = 1e-8
        )
        effects <- c("beta[1,1]", "beta[2,1]", "beta[1,2]", "beta[2,2]")
        testthat::expect_equal(
          object = coef(object = intercept)[[1]][effects],
          expected = coef(object = mean_reverting)[[1]][effects],
          tolerance = 1e-4
        )
        # the price: a sampling covariance matrix that is far less
        # well conditioned
        testthat::expect_lt(
          object = intercept$diagnostics$vcov_eigen_ratio,
          expected = 1e-4 * mean_reverting$diagnostics$vcov_eigen_ratio
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "standard errors, a drift small per interval"),
      code = {
        testthat::skip_on_cran()
        # `effects` and its standard errors do not depend on `center`.
        # With short intervals the drift matrix is small in internal
        # units, and a Hessian step that is too large for it gave
        # standard errors that are too small with `center = FALSE`
        # (0.2% here, up to 5% in longer series)
        h <- 0.02
        drift <- h * matrix(data = c(-0.4, 0.2, 0, -0.5), nrow = k)
        # the matrix exponential of the drift over one interval
        transition <- diag(x = k) + drift + drift %*% drift / 2 +
          drift %*% drift %*% drift / 6
        n <- 150
        set.seed(seed = 2)
        y <- matrix(data = 0, nrow = n, ncol = k)
        for (t in seq_len(length.out = n)[-1]) {
          y[t, ] <- transition %*% y[t - 1, ] +
            sqrt(x = h) * stats::rnorm(n = k)
        }
        dense <- data.frame(
          id = 1,
          time = h * (seq_len(length.out = n) - 1),
          y1 = y[, 1] + 5,
          y2 = y[, 2] + 5
        )
        SE <- function(center) {
          fit <- FitVARMxID(
            data = dense,
            observed = observed,
            id = "id",
            ct = TRUE,
            time = "time",
            center = center,
            control = FitVARMxIDControl(
              seed = 1,
              ncores = 1,
              silent = TRUE
            )
          )
          testthat::expect_true(object = fit$converged[[1]])
          out <- vcov(object = fit, sqrt = TRUE)[[1]]
          out[grepl(pattern = "^beta", x = names(x = out))]
        }
        testthat::expect_lt(
          object = max(
            abs(x = log(x = SE(center = FALSE) / SE(center = TRUE)))
          ),
          expected = 1e-4
        )
      }
    )
  },
  text = "test-fitVARMxID-scale"
)
