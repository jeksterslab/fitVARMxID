## ---- test-external-fitVARMxID-likelihood
# Correctness check, without sampling error (spec 2026-12-16-sim-correctness,
# Layer 1). The reference is the -2 log-likelihood of one series in base R,
# from the equations in the help page of FitVARMxID(): the stacked mean and
# covariance matrix of the series, then the multivariate normal density.
# It uses no OpenMx, no Kalman filter, and no simStateSpace.
# Run before every release, in the image, with testthat::test_file().
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    Steps <- function(beta, gaps, ct) {
      # the transition matrix of each interval
      lapply(
        X = gaps,
        FUN = function(gap) {
          if (ct) {
            as.matrix(x = Matrix::expm(x = beta * gap))
          } else {
            beta
          }
        }
      )
    }
    Stationary <- function(beta, psi, ct) {
      # the covariance matrix of the stationary process
      k <- nrow(x = beta)
      iden <- diag(x = k)
      lhs <- if (ct) {
        -(beta %x% iden + iden %x% beta)
      } else {
        diag(x = k * k) - beta %x% beta
      }
      matrix(data = solve(a = lhs, b = c(psi)), nrow = k)
    }
    Implied <- function(par, gaps, ct) {
      k <- nrow(x = par$beta)
      len <- length(x = gaps) + 1
      v <- Stationary(beta = par$beta, psi = par$psi, ct = ct)
      v <- 0.5 * (v + t(x = v))
      steps <- Steps(beta = par$beta, gaps = gaps, ct = ct)
      sigma <- matrix(data = 0, nrow = k * len, ncol = k * len)
      sigma[seq_len(length.out = k), seq_len(length.out = k)] <- v
      for (j in seq_len(length.out = len - 1)) {
        now <- j * k + seq_len(length.out = k)
        old <- seq_len(length.out = j * k)
        last <- (j - 1) * k + seq_len(length.out = k)
        cross <- steps[[j]] %*% sigma[last, old, drop = FALSE]
        sigma[now, old] <- cross
        sigma[old, now] <- t(x = cross)
        sigma[now, now] <- v
      }
      list(
        mean = rep(x = par$mu, times = len),
        sigma = sigma + diag(x = len) %x% par$theta
      )
    }
    Unpack <- function(x, k, ct, center) {
      # the matrices from a named vector of coef()
      Fill <- function(block, symmetric) {
        out <- matrix(data = 0, nrow = k, ncol = k)
        for (a in seq_len(length.out = k)) {
          for (b in seq_len(length.out = k)) {
            name <- paste0(block, "[", a, ",", b, "]")
            if (name %in% names(x = x)) {
              out[a, b] <- x[[name]]
              if (symmetric) {
                out[b, a] <- x[[name]]
              }
            }
          }
        }
        out
      }
      beta <- Fill(block = "beta", symmetric = FALSE)
      first <- if (center) {
        "mu"
      } else {
        "alpha"
      }
      first <- unname(
        obj = x[paste0(first, "[", seq_len(length.out = k), ",1]")]
      )
      mu <- if (center) {
        first
      } else if (ct) {
        c(-solve(a = beta, b = first))
      } else {
        c(solve(a = diag(x = k) - beta, b = first))
      }
      list(
        mu = mu,
        beta = beta,
        psi = Fill(block = "psi", symmetric = TRUE),
        theta = Fill(block = "theta", symmetric = TRUE)
      )
    }
    Reference <- function(x, y, gaps, ct, center) {
      # -2 log-likelihood of one series (rows: time) at coef()
      out <- tryCatch(
        expr = {
          par <- Unpack(x = x, k = ncol(x = y), ct = ct, center = center)
          moments <- Implied(par = par, gaps = gaps, ct = ct)
          root <- chol(x = moments$sigma)
          z <- backsolve(
            r = root,
            x = c(t(x = y)) - moments$mean,
            transpose = TRUE
          )
          length(x = z) * log(x = 2 * pi) +
            2 * sum(log(x = diag(x = root))) + sum(z^2)
        },
        error = function(e) {
          1e10
        }
      )
      out
    }
    Generate <- function(n, par, gaps, ct) {
      # n series from the implied moments
      moments <- Implied(par = par, gaps = gaps, ct = ct)
      root <- chol(x = moments$sigma)
      k <- length(x = par$mu)
      do.call(
        what = "rbind",
        args = lapply(
          X = seq_len(length.out = n),
          FUN = function(id) {
            y <- moments$mean + c(
              crossprod(
                x = root,
                y = stats::rnorm(n = length(x = moments$mean))
              )
            )
            y <- matrix(data = y, ncol = k, byrow = TRUE)
            data.frame(
              id = id,
              time = cumsum(x = c(0, gaps)),
              y1 = y[, 1],
              y2 = y[, 2]
            )
          }
        )
      )
    }
    Fit <- function(data, case, center = TRUE, stable = FALSE) {
      fitVARMxID::FitVARMxID(
        data = data,
        observed = c("y1", "y2"),
        id = "id",
        time = if (case$ct) {
          "time"
        } else {
          NULL
        },
        ct = case$ct,
        center = center,
        error = if (case$error) {
          "diag"
        } else {
          "none"
        },
        stable = stable,
        control = fitVARMxID::FitVARMxIDControl(
          seed = 42,
          silent = TRUE,
          ncores = 1
        )
      )
    }
    psi <- matrix(data = c(1, 0.3, 0.3, 1), nrow = 2)
    beta_dt <- matrix(data = c(0.6, 0.2, -0.1, 0.5), nrow = 2)
    # not symmetric: finds the OpenMx transpose bug (before 2.23.3)
    beta_ct <- matrix(data = c(-0.6, 0.5, -0.1, -0.4), nrow = 2)
    uneven <- rep(x = c(0.2, 0.5, 1.3, 0.7), length.out = 49)
    cases <- list(
      dt = list(ct = FALSE, error = FALSE, gaps = rep(x = 1, times = 49)),
      ct = list(ct = TRUE, error = FALSE, gaps = rep(x = 0.5, times = 49)),
      ct_uneven = list(ct = TRUE, error = FALSE, gaps = uneven),
      dt_error = list(ct = FALSE, error = TRUE, gaps = rep(x = 1, times = 199)),
      ct_error = list(
        ct = TRUE,
        error = TRUE,
        gaps = rep(x = 0.5, times = 199)
      )
    )
    n <- 3
    for (name in names(x = cases)) {
      case <- cases[[name]]
      set.seed(seed = 20261216 + match(x = name, table = names(x = cases)))
      data <- Generate(
        n = n,
        par = list(
          mu = c(1, 2),
          beta = if (case$ct) {
            beta_ct
          } else {
            beta_dt
          },
          psi = psi,
          theta = if (case$error) {
            0.5 * diag(x = 2)
          } else {
            0 * diag(x = 2)
          }
        ),
        gaps = case$gaps,
        ct = case$ct
      )
      fits <- list(
        center = Fit(data = data, case = case),
        intercept = Fit(data = data, case = case, center = FALSE),
        stable = Fit(data = data, case = case, stable = TRUE)
      )
      alone <- lapply(
        X = seq_len(length.out = n),
        FUN = function(id) {
          Fit(data = data[data$id == id, ], case = case)
        }
      )
      for (id in seq_len(length.out = n)) {
        y <- as.matrix(x = data[data$id == id, c("y1", "y2")])
        Minus2LL <- function(x, center) {
          Reference(
            x = x,
            y = y,
            gaps = case$gaps,
            ct = case$ct,
            center = center
          )
        }
        rows <- lapply(
          X = names(x = fits),
          FUN = function(type) {
            fit <- fits[[type]]
            center <- type != "intercept"
            est <- stats::coef(object = fit)[[id]]
            cov_fit <- stats::vcov(object = fit)[[id]]
            se <- sqrt(x = diag(x = cov_fit))
            m2ll <- fit$diagnostics$minus2ll[id]
            at_bound <- !is.na(x = fit$diagnostics$at_bounds[id]) ||
              !is.na(x = fit$diagnostics$var_near_zero[id])
            value <- Minus2LL(x = est, center = center)
            best <- stats::optim(
              par = est,
              fn = Minus2LL,
              center = center,
              method = "BFGS",
              control = list(reltol = 1e-12, maxit = 200)
            )$value
            hessian <- stats::optimHess(
              par = est,
              fn = Minus2LL,
              center = center
            )
            cov_ref <- solve(a = 0.5 * hessian)
            se_ref <- sqrt(x = diag(x = cov_ref))
            wrong <- est
            wrong["beta[2,1]"] <- wrong["beta[2,1]"] + 0.03
            data.frame(
              case = name,
              id = id,
              type = type,
              converged = unname(obj = fitVARMxID::converged(object = fit)[id]),
              at_bound = at_bound,
              m2ll = m2ll,
              value = abs(x = value - m2ll),
              optimum = m2ll - best,
              se = max(abs(x = se / se_ref - 1)),
              # the covariances too, on the scale of the correlations
              cov = max(
                abs(
                  x = (cov_fit - cov_ref) / outer(X = se_ref, Y = se_ref)
                )
              ),
              negative = abs(x = Minus2LL(x = wrong, center = center) - m2ll)
            )
          }
        )
        rows <- do.call(what = "rbind", args = rows)
        par <- lapply(
          X = names(x = fits),
          FUN = function(type) {
            unlist(
              x = Unpack(
                x = stats::coef(object = fits[[type]])[[id]],
                k = 2,
                ct = case$ct,
                center = type != "intercept"
              )
            )
          }
        )
        rows$same_m2ll <- abs(x = rows$m2ll - rows$m2ll[1])
        rows$same_est <- vapply(
          X = par,
          FUN = function(x) {
            max(abs(x = x - par[[1]]))
          },
          FUN.VALUE = numeric(length = 1)
        )
        rows$alone <- max(
          abs(
            x = stats::coef(object = fits$center)[[id]] -
              stats::coef(object = alone[[id]])[[1]]
          )
        )
        print(x = format(x = rows, digits = 3), row.names = FALSE)
        testthat::test_that(
          desc = paste(text, name, "id", id),
          code = {
            testthat::expect_true(object = all(rows$converged))
            testthat::expect_true(
              object = all(rows$value < 1e-6 * abs(x = rows$m2ll))
            )
            testthat::expect_true(object = all(rows$optimum < 1e-4))
            testthat::expect_true(
              object = all(rows$at_bound | rows$se < 0.01)
            )
            testthat::expect_true(
              object = all(rows$at_bound | rows$cov < 0.02)
            )
            testthat::expect_true(object = all(rows$same_m2ll < 1e-4))
            testthat::expect_true(object = all(rows$same_est < 1e-2))
            testthat::expect_true(object = all(rows$alone < 1e-3))
            # the negative control: a wrong coefficient is found
            testthat::expect_true(
              object = all(rows$negative > 1e-6 * abs(x = rows$m2ll))
            )
          }
        )
      }
    }
  },
  text = "test-external-fitVARMxID-likelihood"
)
