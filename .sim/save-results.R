# Rscript save-results.R; run from .sim/ after sum-layer2.R
# packs the raw cells, which are only on scratch, into results/, and checks
# that they reproduce the summary
for (file in list.files(path = "fun", pattern = "\\.R$", full.names = TRUE)) {
  source(file = file)
}
args <- new.env()
sys.source(file = "sim-args.R", envir = args)
files <- list.files(
  path = "output/layer2",
  pattern = "\\.Rds$",
  full.names = TRUE
)
stopifnot(length(x = files) == args$tasks * args$reps)
cells <- do.call(
  what = "rbind",
  args = lapply(
    X = files,
    FUN = function(file) {
      x <- readRDS(file = file)
      data.frame(
        model = x$condition$name,
        repid = x$repid,
        seed = x$seed,
        commit = x$commit,
        as.list(x = x$versions)
      )
    }
  )
)
result <- "results/layer2-replications.Rds"
saveRDS(
  object = list(cells = cells, fits = Collect(dir = "output/layer2")),
  file = result,
  compress = "xz"
)
saved <- readRDS(file = result)
summary <- readRDS(file = "results/layer2-summary.Rds")
stopifnot(
  identical(
    x = SumParameters(data = saved$fits),
    y = summary$parameters
  ),
  identical(x = SumFits(data = saved$fits), y = summary$fits)
)
cat(
  "saved:",
  nrow(x = cells),
  "cells;",
  nrow(x = saved$fits),
  "rows;",
  round(x = file.size(result) / 1e6, digits = 1),
  "MB;",
  "they reproduce the summary\n"
)
