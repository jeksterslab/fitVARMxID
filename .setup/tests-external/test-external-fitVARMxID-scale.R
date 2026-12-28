## ---- test-external-fitVARMxID-scale
# The likelihood in other units, with no optimizer and no OpenMx (spec
# 2026-12-21-scale-evidence, part A). The -2 log-likelihood of the Kalman
# filter in base R (.sim/fun/kalman.R) of the rescaled data at the converted
# parameters is that of the original data plus 2 * sum(n_j * log(s_j)).
# The factors are those of the package (.FitVARMxIDScaleFactor()).
# Run before every release, in the image, from the project folder.
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    root <- Sys.getenv(x = "FITVARMXID_PROJECT", unset = getwd())
    while (
      !file.exists(file.path(root, ".sim", "fun", "kalman.R")) &&
        dirname(path = root) != root
    ) {
      root <- dirname(path = root)
    }
    env <- new.env()
    sys.source(
      file = file.path(root, ".sim", "fun", "kalman.R"),
      envir = env
    )
    k <- 2
    n <- 60
    Draw <- function(ct, error) {
      # random parameters with a stationary `beta`
      Cov <- function() {
        l <- matrix(data = stats::rnorm(n = k * k), nrow = k)
        crossprod(x = l) + 0.2 * diag(x = k)
      }
      beta <- matrix(data = stats::rnorm(n = k * k, sd = 0.5), nrow = k)
      eig <- eigen(x = beta, only.values = TRUE)$values
      beta <- if (ct) {
        beta - (max(Re(z = eig)) + stats::runif(n = 1, 0.1, 1)) * diag(x = k)
      } else {
        beta * stats::runif(n = 1, 0.2, 0.95) / max(Mod(z = eig))
      }
      list(
        mu = stats::rnorm(n = k),
        beta = beta,
        psi = Cov(),
        theta = if (error) {
          Cov()
        } else {
          matrix(data = 0, nrow = k, ncol = k)
        }
      )
    }
    Convert <- function(par, s, u) {
      scale <- list(observed = s, time = u)
      out <- lapply(
        X = names(x = par),
        FUN = function(name) {
          par[[name]] * fitVARMxID:::.FitVARMxIDScaleFactor(
            name = name,
            scale = scale
          )
        }
      )
      names(x = out) <- names(x = par)
      out
    }
    cases <- expand.grid(
      ct = c(FALSE, TRUE),
      error = c(FALSE, TRUE),
      missing = c(FALSE, TRUE)
    )
    for (case in seq_len(length.out = nrow(x = cases))) {
      ct <- cases$ct[case]
      error <- cases$error[case]
      set.seed(seed = 20261221 + case)
      worst <- 0
      wrong <- Inf
      for (r in seq_len(length.out = 20)) {
        par <- Draw(ct = ct, error = error)
        y <- matrix(data = stats::rnorm(n = n * k, sd = 2), ncol = k)
        if (cases$missing[case]) {
          y[sample(x = n * k, size = 20)] <- NA
        }
        gaps <- if (ct) {
          sample(x = c(0.2, 0.5, 1.3), size = n - 1, replace = TRUE)
        } else {
          rep(x = 1, times = n - 1)
        }
        s <- 10^stats::runif(n = k, min = -3, max = 4)
        u <- if (ct) {
          10^stats::runif(n = 1, min = -3, max = 4)
        } else {
          1
        }
        old <- env$Kalman(par = par, y = y, gaps = gaps, ct = ct)
        Error <- function(par) {
          new <- env$Kalman(
            par = par,
            y = sweep(x = y, MARGIN = 2, STATS = s, FUN = "*"),
            gaps = gaps * u,
            ct = ct
          )
          expected <- old + 2 * sum(colSums(x = !is.na(x = y)) * log(x = s))
          abs(x = new - expected) / abs(x = expected)
        }
        new <- Convert(par = par, s = s, u = u)
        worst <- max(worst, Error(par = new))
        # the negative control: the noise not converted for one variable
        bad <- new
        bad$psi[1, 1] <- bad$psi[1, 1] * 1.01
        wrong <- min(wrong, Error(par = bad))
      }
      cat(
        "ct",
        ct,
        "error",
        error,
        "missing",
        cases$missing[case],
        "worst",
        format(x = worst, digits = 3),
        "negative control",
        format(x = wrong, digits = 3),
        "\n"
      )
      testthat::test_that(
        desc = paste(text, "case", case),
        code = {
          testthat::expect_lt(object = worst, expected = 1e-10)
          testthat::expect_gt(object = wrong, expected = 1e-10)
        }
      )
    }
    testthat::test_that(
      desc = paste(text, "equal variances need one unit"),
      code = {
        # claim 2: the constraint psi[1,1] = psi[2,2] is kept by one unit
        # for both variables, and broken by a unit for each
        Equal <- function(s) {
          psi <- Convert(
            par = list(psi = 0.7 * diag(x = k)),
            s = s,
            u = 1
          )$psi
          isTRUE(x = all.equal(target = psi[1, 1], current = psi[2, 2]))
        }
        testthat::expect_true(object = Equal(s = c(30, 30)))
        testthat::expect_false(object = Equal(s = c(30, 1)))
      }
    )
  },
  text = "test-external-fitVARMxID-scale"
)
