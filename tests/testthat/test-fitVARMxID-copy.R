## ---- test-fitVARMxID-copy
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    set.seed(seed = 42)
    k <- 2
    n <- 3
    Data <- function(ct) {
      args <- list(
        n = n,
        time = 40,
        mu0 = rep(x = 0, times = k),
        sigma0_l = diag(x = k)
      )
      as.data.frame(
        x = if (ct) {
          do.call(
            what = simStateSpace::SimSSMOUFixed,
            args = c(
              args,
              list(
                delta_t = 0.5,
                mu = rep(x = 1, times = k),
                phi = -0.5 * diag(x = k),
                sigma_l = diag(x = k),
                nu = rep(x = 0, times = k),
                lambda = diag(x = k),
                theta_l = 0.5 * diag(x = k)
              )
            )
          )
        } else {
          do.call(
            what = simStateSpace::SimSSMVARFixed,
            args = c(
              args,
              list(
                alpha = rep(x = 1, times = k),
                beta = 0.5 * diag(x = k),
                psi_l = diag(x = k)
              )
            )
          )
        }
      )
    }
    # the models of one call, without fitting them
    Models <- function(data,
                       ct,
                       ...) {
      args <- fitVARMxID:::.FitVARMxIDArgs(
        data = data,
        observed = paste0("y", seq_len(length.out = k)),
        id = "id",
        time = if (ct) {
          "time"
        } else {
          NULL
        },
        ct = ct,
        control = FitVARMxIDControl(ncores = 1, silent = TRUE),
        dots = list(),
        ...
      )$args
      fun <- fitVARMxID:::.FitVARMxIDStarts
      starts <- do.call(
        what = fun,
        args = args[names(x = formals(fun = fun))]
      )
      args[names(x = starts)] <- starts
      fun <- fitVARMxID:::.FitVARMxIDBuildModelID
      do.call(
        what = fun,
        args = args[names(x = formals(fun = fun))]
      )
    }
    defaults <- list(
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
      start = "data",
      se = "model",
      bias_correct = FALSE
    )
    cases <- list(
      default = list(),
      intercept = list(center = FALSE),
      error = list(error = "diag"),
      diagonal = list(noise = "diag"),
      equal = list(equal = list(noise = TRUE)),
      stable = list(stable = TRUE),
      fixed = list(free = list(noise = FALSE))
    )
    testthat::test_that(
      desc = paste(text, "a joint call builds the models of separate calls"),
      code = {
        testthat::skip_on_cran()
        for (ct in c(FALSE, TRUE)) {
          data <- Data(ct = ct)
          for (case in names(x = cases)) {
            args <- utils::modifyList(
              x = defaults,
              val = cases[[case]]
            )
            joint <- do.call(
              what = Models,
              args = c(list(data = data, ct = ct), args)
            )
            for (id in seq_len(length.out = n)) {
              alone <- do.call(
                what = Models,
                args = c(
                  list(data = data[data$id == id, ], ct = ct),
                  args
                )
              )
              testthat::expect_identical(
                object = joint[[id]],
                expected = alone[[1]],
                info = paste(case, ct, id)
              )
            }
          }
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "one full build for each set of units"),
      code = {
        testthat::skip_on_cran()
        # a counter of the full builds
        builds <- 0L
        build <- fitVARMxID:::.FitVARMxIDModelID
        testthat::local_mocked_bindings(
          .FitVARMxIDModelID = function(...) {
            builds <<- builds + 1L
            build(...)
          },
          .package = "fitVARMxID"
        )
        # the time factor of id 3: 0.9 keeps its unit of time (a power
        # of 2), 0.5 gives it its own
        cases <- list(
          list(ct = FALSE, factor = 1, expected = 1L),
          list(ct = TRUE, factor = 0.9, expected = 1L),
          list(ct = TRUE, factor = 0.5, expected = 2L)
        )
        for (case in cases) {
          ct <- case$ct
          data <- Data(ct = ct)
          # id 2 with missing values, id 3 with its own times
          data$y1[data$id == 2][c(3, 7, 8)] <- NA
          if (ct) {
            data$time[data$id == 3] <- case$factor *
              data$time[data$id == 3]
          }
          builds <- 0L
          joint <- do.call(
            what = Models,
            args = c(list(data = data, ct = ct), defaults)
          )
          testthat::expect_identical(
            object = builds,
            expected = case$expected
          )
          for (id in seq_len(length.out = n)) {
            alone <- do.call(
              what = Models,
              args = c(
                list(data = data[data$id == id, ], ct = ct),
                defaults
              )
            )
            testthat::expect_identical(
              object = joint[[id]],
              expected = alone[[1]],
              info = paste(ct, case$factor, id)
            )
          }
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "an id with a character that OpenMx refuses"),
      code = {
        testthat::skip_on_cran()
        data <- Data(ct = FALSE)
        data$id <- c("a", "b.1", "c")[data$id]
        out <- do.call(
          what = Models,
          args = c(list(data = data, ct = FALSE), defaults)
        )
        testthat::expect_s4_class(object = out[["a"]], class = "MxModel")
        testthat::expect_s4_class(object = out[["b.1"]], class = "MxModel")
        testthat::expect_identical(
          object = out[["b.1"]]@name,
          expected = "DTVAR_IDb_1"
        )
        testthat::expect_s4_class(object = out[["c"]], class = "MxModel")
      }
    )
  },
  text = "test-fitVARMxID-copy"
)
