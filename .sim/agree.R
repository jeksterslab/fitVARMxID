# Rscript agree.R <taskid> <from> <to> <cells dir> <output dir>
# the Kalman filter checks of cells on disk; run from .sim/
argv <- commandArgs(trailingOnly = TRUE)
for (file in list.files(path = "fun", pattern = "\\.R$", full.names = TRUE)) {
  source(file = file)
}
args <- new.env()
sys.source(file = "sim-args.R", envir = args)
taskid <- as.integer(x = argv[1])
repids <- seq.int(from = as.integer(x = argv[2]), to = as.integer(x = argv[3]))
for (repid in repids) {
  tryCatch(
    expr = {
      AgreeCell(
        taskid = taskid,
        repid = repid,
        cells = argv[4],
        dir = argv[5],
        args = args
      )
    },
    error = function(e) {
      cat("check taskid:", taskid, "repid:", repid, "\n")
      cat(conditionMessage(c = e), "\n")
    }
  )
}
