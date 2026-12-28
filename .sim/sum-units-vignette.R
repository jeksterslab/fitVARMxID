# Rscript sum-units-vignette.R [summary file] [csv]; run from .sim/
# The table of vignette("units"): usable % and median seconds of the arms
# `scaled` and `data`, by unit. It reads the summary; it fits nothing.
argv <- commandArgs(trailingOnly = TRUE)
result <- if (length(x = argv) > 0) {
  argv[1]
} else {
  "results/units-summary.Rds"
}
csv <- if (length(x = argv) > 1) {
  argv[2]
} else {
  "../.setup/vignettes/units-summary.csv"
}
units <- readRDS(file = result)
summary <- units$summary
summary <- summary[summary$arm %in% c("scaled", "data"), , drop = FALSE]
wide <- stats::reshape(
  data = data.frame(
    summary[, c("model", "unit", "arm")],
    usable = 100 * summary$usable,
    seconds = signif(x = summary$seconds, digits = 3)
  ),
  idvar = c("model", "unit"),
  timevar = "arm",
  direction = "wide",
  sep = "_"
)
# the order of .sim/README.md
models <- c("dt-units", "dt-error-units", "ct-units")
units_order <- c(
  "data x 0.001", "data x 0.03", "time x 0.001", "time x 1/60", "x 1",
  "data x 30", "data x 100", "data x 1000", "y1 x 30", "y1 x 1000",
  "time x 24", "time x 60", "time x 1440", "time x 3600",
  "time x 60, data x 100"
)
stopifnot(
  all(wide$model %in% models),
  all(wide$unit %in% units_order),
  nrow(x = wide) == 24
)
wide <- wide[
  order(
    match(x = wide$model, table = models),
    match(x = wide$unit, table = units_order)
  ),
  c(
    "model", "unit",
    "usable_scaled", "seconds_scaled", "usable_data", "seconds_data"
  )
]
wide$reps <- unique(x = summary$reps)
wide$commit <- units$commit
utils::write.csv(x = wide, file = csv, row.names = FALSE)
print(x = wide, row.names = FALSE)
