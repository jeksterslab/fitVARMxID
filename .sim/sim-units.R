# Rscript sim-units.R <taskid> <from> <to> <output dir> <commit>
# run from .sim/; LIB: a library to use before the project's
argv <- commandArgs(trailingOnly = TRUE)
lib <- Sys.getenv(x = "LIB")
if (nzchar(x = lib) && !dir.exists(paths = lib)) {
  stop("LIB is not a folder: ", lib)
}
.libPaths(new = c(lib[nzchar(x = lib)], "../.library", .libPaths()))
suppressPackageStartupMessages(expr = library(package = "fitVARMxID"))
if (!"scale" %in% names(x = formals(fun = FitVARMxIDControl))) {
  stop("the installed fitVARMxID has no `scale`: update .library first")
}
if ("free" %in% eval(expr = formals(fun = FitVARMxID)$initial)) {
  stop("fitVARMxID has `initial = \"free\"`: update .library or set LIB")
}
for (file in list.files(path = "fun", pattern = "\\.R$", full.names = TRUE)) {
  source(file = file)
}
args <- new.env()
sys.source(file = "sim-args-units.R", envir = args)
taskid <- as.integer(x = argv[1])
repids <- seq.int(
  from = as.integer(x = argv[2]),
  to = as.integer(x = argv[3])
)
for (repid in repids) {
  tryCatch(
    expr = {
      RunCellUnits(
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
