# conditions and replications of Layer 2
# the spec is 2026-12-16-sim-correctness in .setup/ai/specs/
conditions <- c(
  "dt",
  "ct",
  "ct-irregular",
  "dt-error",
  "ct-error",
  "dt-short",
  # added to explain flags: 4 times the time span
  "ct-long",
  "dt-error-long"
)
tasks <- length(x = conditions)
reps <- 500L
# replications per array element, one value per condition
block_size <- c(100L, 50L, 250L, 250L, 250L, 250L, 100L, 100L)
# a failed fit is a result: no cell gets a new seed
attempts <- 1L
overwrite <- FALSE
