#' Check the Fitting Options of FitVARMxID
#'
#' @param control List.
#'   The options from [FitVARMxIDControl()].
#'
#' @return Returns `TRUE` invisibly, or stops with an error.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.CheckFitVARMxIDControl <- function(control) {
  needed <- c(
    "tries_explore",
    "tries_local",
    "max_attempts",
    "rescue",
    "silent",
    "scale"
  )
  if (!is.list(x = control) || !all(needed %in% names(x = control))) {
    stop(
      "`control` must be the output of `FitVARMxIDControl()`."
    )
  }
  count <- c(
    "tries_explore",
    "tries_local",
    "max_attempts"
  )
  for (i in count) {
    x <- control[[i]]
    ok <- is.numeric(x = x) && length(x = x) == 1 && is.finite(x = x) &&
      x >= 0 && x == round(x = x)
    if (!ok) {
      stop(
        paste0(
          "`",
          i,
          "` must be a single nonnegative integer."
        )
      )
    }
  }
  for (i in c("rescue", "silent", "scale")) {
    x <- control[[i]]
    if (!(is.logical(x = x) && length(x = x) == 1 && !is.na(x = x))) {
      stop(
        paste0(
          "`",
          i,
          "` must be `TRUE` or `FALSE`."
        )
      )
    }
  }
  seed <- control$seed
  ok <- is.null(x = seed) ||
    (is.numeric(x = seed) && length(x = seed) == 1 && is.finite(x = seed))
  if (!ok) {
    stop(
      "`seed` must be `NULL` or a single number."
    )
  }
  ncores <- control$ncores
  ok <- is.null(x = ncores) || (
    is.numeric(x = ncores) && length(x = ncores) == 1 &&
      is.finite(x = ncores) && ncores >= 1
  )
  if (!ok) {
    stop(
      "`ncores` must be `NULL` or a positive integer."
    )
  }
  invisible(x = TRUE)
}
