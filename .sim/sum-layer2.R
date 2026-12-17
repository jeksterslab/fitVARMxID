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
out <- list(
  parameters = SumParameters(data = data),
  fits = SumFits(data = data),
  commit = argv[1],
  date = Sys.Date()
)
dir.create(path = dirname(path = result), showWarnings = FALSE)
saveRDS(object = out, file = result, compress = "xz")
options(width = 200)
print(x = out$fits, row.names = FALSE)
flagged <- out$parameters[
  with(
    data = out$parameters,
    expr = flag_coverage | flag_bias | flag_se | no_se > 0
  ),
]
cat("\nflagged:", nrow(x = flagged), "of", nrow(x = out$parameters), "\n")
print(x = format(x = flagged, digits = 3), row.names = FALSE)
