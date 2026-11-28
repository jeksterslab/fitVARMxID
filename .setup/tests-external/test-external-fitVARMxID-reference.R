## ---- test-external-fitVARMxID-reference
# Results check: every exported function and method, run on the examples
# frozen in `reference/fitVARMxID-examples.txt` with fixed seeds
# (small `n` and `time`; `seed = 42` and `ncores = 1` in every fit,
# except one fit with two workers), against the reference outputs in
# `reference/fitVARMxID-reference.csv`
# (one row per call: a hash and summaries of the numbers it returns).
# A fitted `varmxid` object is reduced to the numbers that do not depend
# on the clock: `converged`, the pass that ended each fit, the -2
# log-likelihood, the estimates and standard errors of each id
# (OpenMx), or each id's output without `seconds` (`method = "ols"`),
# and the robust output.
# The first run, without the CSV, writes it.
lapply(
  X = 1,
  FUN = function(i,
                 text,
                 folder,
                 tol) {
    message(text)
    examples_file <- file.path(folder, "fitVARMxID-examples.txt")
    reference_file <- file.path(folder, "fitVARMxID-reference.csv")
    lines <- readLines(con = examples_file)
    starts <- grep(pattern = "^## ---- ", x = lines)
    ends <- c(starts[-1] - 1, length(x = lines))
    funs <- sub(pattern = "^## ---- ", replacement = "", x = lines[starts])
    wrapped <- list(
      print = base::print,
      summary = base::summary,
      confint = stats::confint,
      vcov = stats::vcov,
      coef = stats::coef,
      plot = graphics::plot,
      converged = getExportedValue(ns = "fitVARMxID", name = "converged"),
      InvLDL = getExportedValue(ns = "fitVARMxID", name = "InvLDL"),
      InvSoftplus = getExportedValue(ns = "fitVARMxID", name = "InvSoftplus")
    )
    steps <- c("run", "tryhard", "rescue1", "rescue2", "ols")
    Strip <- function(object) {
      if (!inherits(x = object, what = "varmxid")) {
        object
      } else {
        output <- lapply(
          X = object$output,
          FUN = function(x) {
            if (methods::is(object = x, class2 = "MxModel")) {
              list(
                minimum = x$output$minimum,
                estimate = x$output$estimate,
                standard_errors = x$output$standardErrors
              )
            } else if (is.list(x = x)) {
              x[setdiff(x = names(x = x), y = "seconds")]
            } else {
              x
            }
          }
        )
        list(
          converged = object$converged,
          step = match(x = object$fitting$step, table = steps),
          output = output,
          robust = object$robust
        )
      }
    }
    Numbers <- function(object) {
      out <- rapply(
        object = list(Strip(object = object)),
        f = function(x) {
          if (is.numeric(x = x) || is.logical(x = x)) {
            as.double(x = x)
          } else {
            NULL
          }
        },
        how = "unlist"
      )
      out <- as.double(x = unname(obj = out))
      out[is.finite(x = out)]
    }
    rows <- lapply(
      X = seq_along(along.with = funs),
      FUN = function(k) {
        fun <- funs[k]
        calls <- list()
        labels <- character(length = 0)
        env <- new.env(parent = globalenv())
        targets <- c(
          stats::setNames(
            object = list(
              getExportedValue(ns = "fitVARMxID", name = fun)
            ),
            nm = fun
          ),
          wrapped
        )
        for (name in names(x = targets)) {
          local(
            expr = {
              target <- targets[[name]]
              label <- name
              assign(
                x = name,
                value = function(...) {
                  utils::capture.output(
                    out <- target(...)
                  )
                  calls[length(x = calls) + 1] <<- list(out)
                  labels[length(x = labels) + 1] <<- label
                  out
                },
                envir = env
              )
            }
          )
        }
        set.seed(seed = 42)
        exprs <- parse(text = lines[seq(from = starts[k], to = ends[k])])
        for (expr in exprs) {
          eval(expr = expr, envir = env)
        }
        do.call(
          what = rbind,
          args = lapply(
            X = seq_along(along.with = calls),
            FUN = function(j) {
              numbers <- Numbers(object = calls[[j]])
              data.frame(
                fun = fun,
                call = j,
                what = labels[j],
                hash = digest::digest(object = numbers),
                n = length(x = numbers),
                sum = sum(numbers),
                sum_abs = sum(abs(x = numbers)),
                sum_sq = sum(numbers^2)
              )
            }
          )
        )
      }
    )
    current <- do.call(what = rbind, args = rows)
    if (!file.exists(reference_file)) {
      utils::write.csv(
        x = current,
        file = reference_file,
        row.names = FALSE
      )
      message(text, ": reference written: ", reference_file)
    } else {
      reference <- utils::read.csv(file = reference_file)
      message(
        text, ": ",
        sum(current$hash == reference$hash), " of ", nrow(x = reference),
        " calls identical to the bit"
      )
      if (nrow(x = current) == nrow(x = reference)) {
        differ <- current$hash != reference$hash
        if (any(differ)) {
          message(
            text, ": not identical: ",
            paste(
              current$fun[differ], current$call[differ], current$what[differ],
              sep = "/", collapse = ", "
            )
          )
        }
      }
      testthat::test_that(
        desc = paste(text, "matches the reference outputs"),
        code = {
          testthat::expect_equal(
            object = current[, c("fun", "call", "what", "n")],
            expected = reference[, c("fun", "call", "what", "n")]
          )
          testthat::expect_equal(
            object = current[, c("sum", "sum_abs", "sum_sq")],
            expected = reference[, c("sum", "sum_abs", "sum_sq")],
            tolerance = tol
          )
        }
      )
    }
    current
  },
  text = "test-external-fitVARMxID-reference",
  folder = file.path(".setup", "tests-external", "reference"),
  tol = 1e-06
)
