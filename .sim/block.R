# prints "taskid from to" of one array element; with no argument, the number
# of elements. Run from .sim/
argv <- commandArgs(trailingOnly = TRUE)
source(file = "fun/blocks.R")
source(file = "sim-args.R")
blocks <- Blocks(reps = reps, block_size = block_size)
if (length(x = argv) == 0) {
  cat(nrow(x = blocks), "\n")
} else {
  cat(unlist(x = blocks[as.integer(x = argv[1]), ]), "\n")
}
