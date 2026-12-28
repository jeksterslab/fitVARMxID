# Rscript sum-units.R <commit> [cells] [summary file]; run from .sim/
argv <- commandArgs(trailingOnly = TRUE)
for (file in list.files(path = "fun", pattern = "\\.R$", full.names = TRUE)) {
  source(file = file)
}
args <- new.env()
sys.source(file = "sim-args-units.R", envir = args)
cells <- if (length(x = argv) > 1) {
  argv[2]
} else {
  "output/units"
}
result <- if (length(x = argv) > 2) {
  argv[3]
} else {
  "results/units-summary.Rds"
}
data <- CollectUnits(dir = cells, tolerance = args$tolerance)
summary <- SumUnits(data = data, limit = args$limit)
out <- list(
  summary = summary,
  checks = CheckUnits(data = data, summary = summary),
  # every fit: small, and enough to redo the summary
  fits = data,
  limit = args$limit,
  tolerance = args$tolerance,
  commit = argv[1],
  date = Sys.Date()
)
dir.create(path = dirname(path = result), showWarnings = FALSE)
saveRDS(object = out, file = result, compress = "xz")
options(width = 200)
# the main table: the arms side by side
wide <- stats::reshape(
  data = data.frame(
    summary[, c("model", "unit", "arm")],
    usable = 100 * summary$usable,
    false = 100 * (summary$wrong_m2ll + summary$wrong_se),
    none = 100 * (1 - summary$converged),
    seconds = summary$seconds
  ),
  idvar = c("model", "unit"),
  timevar = "arm",
  direction = "wide"
)
cat("\nusable %, false convergence %, no result %, median seconds\n")
print(x = wide, row.names = FALSE, digits = 3)
cat("\nall outcomes\n")
print(x = summary, row.names = FALSE, digits = 3)
cat("\nchecks\n")
print(x = out$checks, row.names = FALSE, digits = 3)
expected <- args$tasks * args$reps
found <- nrow(x = unique(x = data[, c("model", "repid")]))
cat("\ncells:", found, "of", expected, "\n")
