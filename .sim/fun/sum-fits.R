# failures, estimates at a bound, and time of each condition and fit
SumFits <- function(data) {
  fits <- data[!duplicated(x = data[, c("model", "method", "repid", "id")]), ]
  groups <- split(x = fits, f = list(fits$model, fits$method), drop = TRUE)
  out <- lapply(
    X = groups,
    FUN = function(x) {
      data.frame(
        model = x$model[1],
        method = x$method[1],
        reps = nrow(x = x),
        nonconverged = sum(x$failure %in% "nonconvergence"),
        errors = sum(x$failure %in% "error"),
        crashed = sum(x$crashed),
        at_bound = sum(x$at_bound, na.rm = TRUE),
        near_zero = sum(x$near_zero, na.rm = TRUE),
        seconds = stats::median(x = x$seconds),
        seconds_max = max(x$seconds)
      )
    }
  )
  out <- do.call(what = "rbind", args = out)
  rownames(x = out) <- NULL
  out
}
