# one row per model, unit, and arm: the outcomes of Layer 3.
# data: CollectUnits(); limit: the time limit of a fit in seconds
SumUnits <- function(data,
                     limit) {
  key <- paste(data$model, data$unit, data$repid)
  # the same series in the same unit with scale = TRUE
  scaled <- data[data$arm == "scaled", ]
  data$ratio <- data$seconds / scaled$seconds[
    match(
      x = key,
      table = paste(scaled$model, scaled$unit, scaled$repid)
    )
  ]
  # series where every arm converged in this unit
  data$converged <- data$outcome %in% c("usable", "wrong -2LL", "wrong SE")
  data$joint <- stats::ave(
    x = as.numeric(x = data$converged),
    key,
    FUN = min
  ) == 1
  Max <- function(x) {
    x <- x[!is.na(x = x)]
    if (length(x = x) == 0) {
      NA_real_
    } else {
      max(x)
    }
  }
  # in the order of the units and arms of the spec
  first <- unique(x = data[, c("model", "unit", "arm")])
  order_unit <- c(Units(ct = FALSE)$unit, Units(ct = TRUE)$unit)
  first <- first[
    order(
      match(x = first$model, table = unique(x = data$model)),
      match(x = first$unit, table = order_unit),
      match(x = first$arm, table = c("scaled", "data", "fixed"))
    ),
  ]
  out <- lapply(
    X = seq_len(length.out = nrow(x = first)),
    FUN = function(i) {
      x <- data[
        data$model == first$model[i] & data$unit == first$unit[i] &
          data$arm == first$arm[i],
      ]
      Rate <- function(what) {
        mean(x = x$outcome %in% what)
      }
      joint <- x[x$joint, ]
      data.frame(
        first[i, ],
        reps = nrow(x = x),
        boundary = sum(x$boundary),
        usable = Rate(what = "usable"),
        usable_mcse = sqrt(
          x = Rate(what = "usable") * (1 - Rate(what = "usable")) /
            nrow(x = x)
        ),
        converged = mean(x = x$converged),
        wrong_m2ll = Rate(what = "wrong -2LL"),
        wrong_se = Rate(what = "wrong SE"),
        nonconvergence = Rate(what = "nonconvergence"),
        limit = Rate(what = "limit"),
        error = Rate(what = "error"),
        crash = Rate(what = "crash"),
        # a fit at the limit counts as `limit` seconds: a lower bound
        seconds = stats::median(x = x$seconds, na.rm = TRUE),
        seconds_95 = unname(
          obj = stats::quantile(x = x$seconds, probs = 0.95, na.rm = TRUE)
        ),
        ratio = stats::median(x = x$ratio, na.rm = TRUE),
        lower_bound = any(x$seconds >= limit, na.rm = TRUE),
        run = mean(x = x$step %in% "run"),
        distance = Max(x = x$distance),
        log_se = Max(x = x$log_se),
        reps_joint = nrow(x = joint),
        distance_joint = Max(x = joint$distance),
        log_se_joint = Max(x = joint$log_se),
        reported = Max(x = x$reported[x$converged]),
        condition_raw = stats::median(x = x$condition_raw, na.rm = TRUE),
        condition_unit = stats::median(x = x$condition_unit, na.rm = TRUE)
      )
    }
  )
  out <- do.call(what = "rbind", args = out)
  rownames(x = out) <- NULL
  out
}
