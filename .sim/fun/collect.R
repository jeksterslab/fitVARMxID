# every cell, one row per cell, fit, and parameter
# columns "model" (the condition) and "method" (the fit), as SumParameters()
Collect <- function(dir) {
  files <- list.files(path = dir, pattern = "\\.Rds$", full.names = TRUE)
  out <- lapply(
    X = files,
    FUN = function(file) {
      cell <- readRDS(file = file)
      do.call(
        what = "rbind",
        args = lapply(
          X = names(x = cell$fits),
          FUN = function(method) {
            fit <- cell$fits[[method]]
            failed <- is.null(x = fit$est)
            parameter <- if (failed) {
              NA_character_
            } else {
              names(x = fit$est)
            }
            Diagnostic <- function(name) {
              if (failed) {
                NA
              } else {
                !is.na(x = fit$diagnostics[[name]][1])
              }
            }
            data.frame(
              model = cell$condition$name,
              repid = cell$repid,
              method = method,
              failure = fit$failure,
              crashed = cell$crashed,
              at_bound = Diagnostic(name = "at_bounds"),
              near_zero = Diagnostic(name = "var_near_zero"),
              seconds = fit$seconds,
              parameter = parameter,
              population = if (failed) {
                NA_real_
              } else {
                unname(
                  obj = Population(
                    condition = cell$condition,
                    parameter = parameter
                  )
                )
              },
              est = if (failed) {
                NA_real_
              } else {
                unname(obj = fit$est)
              },
              se = if (failed) {
                NA_real_
              } else {
                unname(obj = fit$se[parameter])
              }
            )
          }
        )
      )
    }
  )
  do.call(what = "rbind", args = out)
}
