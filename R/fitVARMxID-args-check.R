#' Check the Data Columns and the Switches of FitVARMxID
#'
#' Runs once per call, before the data are used.
#'
#' @inheritParams FitVARMxID
#'
#' @return `TRUE`, invisibly; an error that names the argument otherwise.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.CheckFitVARMxIDArgs <- function(data,
                                 observed,
                                 id,
                                 time,
                                 ct,
                                 center) {
  Name <- function(x,
                   arg,
                   many) {
    ok <- is.character(x = x) && !anyNA(x = x) && length(x = x) > 0 &&
      (many || length(x = x) == 1)
    if (!ok) {
      stop(
        "`",
        arg,
        "` must be ",
        if (many) {
          "the names of columns of `data`."
        } else {
          "the name of one column of `data`."
        },
        call. = FALSE
      )
    }
    bad <- setdiff(x = x, y = colnames(x = data))
    if (length(x = bad) > 0) {
      stop(
        "`",
        arg,
        "` is not in `data`: ",
        paste0("`", bad, "`", collapse = ", "),
        ".",
        call. = FALSE
      )
    }
  }
  Name(x = observed, arg = "observed", many = TRUE)
  Name(x = id, arg = "id", many = FALSE)
  if (!is.null(x = time)) {
    Name(x = time, arg = "time", many = FALSE)
  }
  if (anyDuplicated(x = observed) > 0) {
    stop(
      "`observed` names a column more than once.",
      call. = FALSE
    )
  }
  data <- as.data.frame(x = data)
  numbers <- vapply(
    X = data[observed],
    FUN = function(x) {
      is.numeric(x = x) || all(is.na(x = x))
    },
    FUN.VALUE = logical(length = 1)
  )
  if (!all(numbers)) {
    stop(
      "The `observed` variables must be numeric: ",
      paste0("`", observed[!numbers], "`", collapse = ", "),
      ".",
      call. = FALSE
    )
  }
  flags <- list(ct = ct, center = center)
  for (i in names(x = flags)) {
    x <- flags[[i]]
    if (!(is.logical(x = x) && length(x = x) == 1 && !is.na(x = x))) {
      stop(
        "`",
        i,
        "` must be `TRUE` or `FALSE`.",
        call. = FALSE
      )
    }
  }
  if (
    ct && !is.null(x = time) &&
      (is.character(x = data[[time]]) || is.factor(x = data[[time]]))
  ) {
    stop(
      "`time` must be a numeric column when `ct = TRUE`.",
      call. = FALSE
    )
  }
  invisible(x = TRUE)
}
