## ---- test-external-fitVARMxID-reference
# Results check: every exported function and method, run on the examples
# frozen in `reference/fitVARMxID-examples.txt` with fixed seeds
# (small `n` and `time`; `seed = 42` and `ncores = 1` in every fit,
# except one fit with two workers), against the reference outputs in
# `reference/fitVARMxID-reference.csv`
# (one row per call: a hash and summaries of the numbers it returns).
# A fitted `varmxid` object is reduced to the numbers that do not depend
# on the clock: `converged`, the pass that ended each fit, the -2
# log-likelihood, the estimates and standard errors of each id in the
# units of the data (OpenMx; the models in `output` are in internal
# units), or each id's output without `seconds` (`method = "ols"`),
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
        estimate <- stats::coef(object = object)
        variance <- stats::vcov(object = object)
        output <- lapply(
          X = stats::setNames(
            object = names(x = object$output),
            nm = names(x = object$output)
          ),
          FUN = function(id) {
            x <- object$output[[id]]
            if (methods::is(object = x, class2 = "MxModel")) {
              diagnostics <- object$diagnostics
              list(
                minimum = diagnostics$minus2ll[
                  as.character(x = diagnostics$id) == id
                ],
                estimate = estimate[[id]],
                standard_errors = sqrt(x = diag(x = variance[[id]]))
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
        text,
        ": ",
        sum(current$hash == reference$hash),
        " of ",
        nrow(x = reference),
        " calls identical to the bit"
      )
      if (nrow(x = current) == nrow(x = reference)) {
        differ <- current$hash != reference$hash
        if (any(differ)) {
          message(
            text,
            ": not identical: ",
            paste(
              current$fun[differ],
              current$call[differ],
              current$what[differ],
              sep = "/",
              collapse = ", "
            )
          )
        }
      }
      # the rows outside the tolerance go to stderr, which knitr does not
      # capture, so a failed build shows them in its log
      Rel <- function(a, b) {
        ifelse(test = b == 0, yes = abs(x = a - b), no = abs(x = a / b - 1))
      }
      cols <- c("fun", "call", "what", "n")
      if (nrow(x = current) != nrow(x = reference)) {
        cat(text, ": rows differ; reference, then current\n", file = stderr())
        utils::write.csv(x = reference[, cols], file = stderr())
        utils::write.csv(x = current[, cols], file = stderr())
      } else {
        far <- current$n != reference$n |
          Rel(a = current$sum, b = reference$sum) > tol |
          Rel(a = current$sum_abs, b = reference$sum_abs) > tol |
          Rel(a = current$sum_sq, b = reference$sum_sq) > tol
        if (any(far)) {
          cat(text, ": outside the tolerance\n", file = stderr())
          utils::write.csv(
            x = data.frame(
              reference[far, cols],
              n_current = current$n[far],
              sum = current$sum[far],
              sum_reference = reference$sum[far],
              sum_abs = current$sum_abs[far],
              sum_abs_reference = reference$sum_abs[far]
            ),
            file = stderr()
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
  folder = rprojroot::is_rstudio_project$find_file(
    ".setup",
    "tests-external",
    "reference"
  ),
  tol = 1e-06
)
