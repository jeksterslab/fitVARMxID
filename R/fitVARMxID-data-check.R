#' Check the Data of Each ID Before Fitting
#'
#' Runs once per call, before the models are built.
#' An id is skipped (not built, not fitted) when it has
#' fewer than `k + 2` time points complete on every observed variable,
#' an observed variable that is constant or all missing,
#' or, in continuous time,
#' a missing, duplicated, or decreasing `time`.
#'
#' @inheritParams FitVARMxID
#'
#' @return A data frame with one row per id (sorted ids)
#'   and the columns `id`, `n_time` (rows),
#'   `n_complete` (rows complete on every observed variable),
#'   and `message` (`NA` for an id that is kept,
#'   otherwise the reason it is skipped).
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.CheckFitVARMxIDData <- function(data,
                                 observed,
                                 id,
                                 time,
                                 ct) {
  k <- length(x = observed)
  ids <- sort(
    x = unique(x = data[[id]])
  )
  rows <- .FitVARMxIDRows(
    data = data,
    id = id
  )
  checks <- lapply(
    X = rows,
    FUN = function(r) {
      y <- as.matrix(x = data[r, observed, drop = FALSE])
      n_complete <- sum(stats::complete.cases(y))
      msg <- character(length = 0)
      if (n_complete < k + 2) {
        msg <- c(
          msg,
          paste0(
            n_complete,
            " complete time points (fewer than k + 2 = ",
            k + 2,
            ")"
          )
        )
      }
      if (any(is.infinite(x = y))) {
        msg <- c(msg, "infinite values")
      }
      flat <- vapply(
        X = seq_len(length.out = k),
        FUN = function(j) {
          x <- y[, j]
          x <- x[!is.na(x = x)]
          length(x = x) == 0 || all(x == x[1])
        },
        FUN.VALUE = logical(length = 1)
      )
      if (any(flat)) {
        msg <- c(
          msg,
          paste0(
            "constant or all-missing variable: ",
            paste0(observed[flat], collapse = ", ")
          )
        )
      }
      if (isTRUE(x = ct)) {
        tt <- data[[time]][r]
        if (!all(is.finite(x = tt))) {
          msg <- c(msg, "missing or infinite `time`")
        } else if (any(diff(x = tt) <= 0)) {
          msg <- c(msg, "duplicated or decreasing `time`")
        }
      }
      data.frame(
        n_time = length(x = r),
        n_complete = n_complete,
        message = if (length(x = msg) == 0) {
          NA_character_
        } else {
          paste0(msg, collapse = "; ")
        },
        stringsAsFactors = FALSE
      )
    }
  )
  out <- do.call(
    what = "rbind",
    # without the ids: a name such as `deparse.level` is an argument
    args = unname(obj = checks)
  )
  out <- cbind(
    data.frame(id = ids, stringsAsFactors = FALSE),
    out
  )
  rownames(x = out) <- NULL
  out
}
