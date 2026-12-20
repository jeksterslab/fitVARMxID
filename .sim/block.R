# prints "taskid from to" of one array element; with no element, the number
# of elements. With "agreement" last: the Kalman filter checks.
# Run from .sim/
argv <- commandArgs(trailingOnly = TRUE)
source(file = "fun/blocks.R")
source(file = "sim-args.R")
blocks <- if ("agreement" %in% argv) {
  Blocks(
    reps = agreement,
    block_size = rep(x = agreement_size, times = tasks)
  )
} else {
  Blocks(reps = reps, block_size = block_size)
}
argv <- setdiff(x = argv, y = "agreement")
if (length(x = argv) == 0) {
  cat(nrow(x = blocks), "\n")
} else {
  cat(unlist(x = blocks[as.integer(x = argv[1]), ]), "\n")
}
