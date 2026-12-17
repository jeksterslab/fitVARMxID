# Rscript sim.R <taskid> <from> <to> <output dir> <commit>
# run from .sim/
argv <- commandArgs(trailingOnly = TRUE)
.libPaths(new = c("../.library", .libPaths()))
suppressPackageStartupMessages(expr = library(package = "fitVARMxID"))
for (file in list.files(path = "fun", pattern = "\\.R$", full.names = TRUE)) {
  source(file = file)
}
args <- new.env()
sys.source(file = "sim-args.R", envir = args)
taskid <- as.integer(x = argv[1])
repids <- seq.int(
  from = as.integer(x = argv[2]),
  to = as.integer(x = argv[3])
)
for (repid in repids) {
  tryCatch(
    expr = {
      RunCell(
        taskid = taskid,
        repid = repid,
        dir = argv[4],
        args = args,
        commit = argv[5]
      )
    },
    error = function(e) {
      cat("check taskid:", taskid, "repid:", repid, "\n")
      cat(conditionMessage(c = e), "\n")
    }
  )
  invisible(x = gc())
}
