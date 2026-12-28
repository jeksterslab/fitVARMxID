# Rscript sum-layer2.R <commit> [cells] [summary file]; run from .sim/
argv <- commandArgs(trailingOnly = TRUE)
for (file in list.files(path = "fun", pattern = "\\.R$", full.names = TRUE)) {
  source(file = file)
}
cells <- if (length(x = argv) > 1) {
  argv[2]
} else {
  "output/layer2"
}
result <- if (length(x = argv) > 2) {
  argv[3]
} else {
  "results/layer2-summary.Rds"
}
data <- Collect(dir = cells)
old <- "output/layer2-singular-covariance"
out <- list(
  parameters = SumParameters(data = data),
  fits = SumFits(data = data),
  agreement = if (dir.exists("output/agreement")) {
    SumAgreement(dir = "output/agreement")
  },
  panel = SumPanel(data = data),
  # the cells of the run before (2026-12-20), with the same seeds
  change = if (dir.exists(old)) {
    SumChange(old = Collect(dir = old), new = data)
  },
  commit = argv[1],
  date = Sys.Date()
)
dir.create(path = dirname(path = result), showWarnings = FALSE)
saveRDS(object = out, file = result, compress = "xz")
options(width = 200)
for (part in c("fits", "agreement", "panel", "change")) {
  cat("\n", part, "\n", sep = "")
  print(x = out[[part]], row.names = FALSE, digits = 3)
}
flagged <- out$parameters[
  with(
    data = out$parameters,
    expr = flag_coverage | flag_bias | flag_se | no_se > 0
  ),
]
cat("\nflagged:", nrow(x = flagged), "of", nrow(x = out$parameters), "\n")
print(x = format(x = flagged, digits = 3), row.names = FALSE)
