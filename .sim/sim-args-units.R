# conditions and replications of Layer 3: does the answer depend on the
# units? The spec is 2026-12-21-scale-evidence (part B) in .setup/ai/specs/
# append only: the seed depends on the position
conditions <- c("dt-units", "dt-error-units", "ct-units")
tasks <- length(x = conditions)
reps <- 200L
# replications per array element, one value per condition: blocks of 44 to
# 67 minutes by the timing run (Slurm 58923487)
block_size <- c(8L, 2L, 4L)
# seconds; a fit that takes longer is killed, and that is its result
limit <- 300
# a usable fit: converged, -2LL within `m2ll` of the reference, and every
# standard error within 5% of the reference
tolerance <- list(m2ll = 0.01, log_se = log(x = 1.05))
# a failed fit is a result: no cell gets a new seed
attempts <- 1L
overwrite <- FALSE
