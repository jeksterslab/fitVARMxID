# the same cells under two versions of the package, fit by fit
SumChange <- function(old,
                      new) {
  key <- c("model", "method", "repid", "id", "parameter")
  both <- merge(
    x = old[, c(key, "est", "se", "failure")],
    y = new[, c(key, "est", "se", "failure")],
    by = key,
    all.x = TRUE,
    suffixes = c("_old", "_new")
  )
  groups <- split(
    x = both,
    f = list(both$model, both$method),
    drop = TRUE
  )
  out <- do.call(
    what = "rbind",
    args = lapply(
      X = groups,
      FUN = function(x) {
        d_est <- abs(x = x$est_new - x$est_old)
        d_se <- abs(x = x$se_new / x$se_old - 1)
        data.frame(
          model = x$model[1],
          method = x$method[1],
          reps = length(x = unique(x = x$repid)),
          unmatched = sum(is.na(x = x$est_new) != is.na(x = x$est_old)),
          failure_changed = sum(
            is.na(x = x$failure_new) != is.na(x = x$failure_old)
          ),
          max_d_est = max(d_est, na.rm = TRUE),
          reps_est = length(x = unique(x = x$repid[which(x = d_est > 1e-5)])),
          max_d_se = max(d_se, na.rm = TRUE),
          reps_se = length(x = unique(x = x$repid[which(x = d_se > 0.01)]))
        )
      }
    )
  )
  rownames(x = out) <- NULL
  out
}
