# dt-panel: each person in the joint call against their own call
SumPanel <- function(data) {
  key <- c("repid", "id", "parameter")
  panel <- data[data$model == "dt-panel", ]
  both <- merge(
    x = panel[panel$method == "joint", c(key, "est", "m2ll")],
    y = panel[panel$method == "alone", c(key, "est", "m2ll")],
    by = key,
    suffixes = c("_joint", "_alone")
  )
  data.frame(
    people = nrow(x = unique(x = both[, c("repid", "id")])),
    max_d_m2ll = max(abs(x = both$m2ll_joint - both$m2ll_alone)),
    max_d_est = max(abs(x = both$est_joint - both$est_alone))
  )
}
