# conditions and replications of Layer 2
# the specs are 2026-12-16-sim-correctness and 2026-12-19-sim-update
# in .setup/ai/specs/
conditions <- c(
  "dt",
  "ct",
  "ct-irregular",
  "dt-error",
  "ct-error",
  "dt-short",
  # added to explain flags: 4 times the time span
  "ct-long",
  "dt-error-long",
  # 2026-12-19-sim-update; append only: the seed depends on the position
  "dt-ols",
  "dt-missing",
  "ct-short",
  "dt-persistent",
  "dt-error-full",
  "dt-panel"
)
tasks <- length(x = conditions)
reps <- 500L
# replications per array element, one value per condition
block_size <- c(
  100L, 50L, 250L, 250L, 250L, 250L, 100L, 100L,
  250L, 250L, 250L, 250L, 250L, 50L
)
# the first replications that the Kalman filter checks, and their blocks
agreement <- 50L
agreement_size <- 10L
# a failed fit is a result: no cell gets a new seed
attempts <- 1L
overwrite <- FALSE
