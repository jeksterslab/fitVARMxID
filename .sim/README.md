# Layer 2: recovery and coverage

Spec: `.setup/ai/specs/2026-12-16-sim-correctness.md`. One replication is one series (one id), simulated with
simStateSpace and fitted with `FitVARMxID()`. Layer 1 (the likelihood, no sampling error) is
`.setup/tests-external/test-external-fitVARMxID-likelihood.R`.

| taskid | Condition | k | T | Fits | Block |
|---|---|---|---|---|---|
| 1 | dt | 3 | 1000 | center, intercept | 100 |
| 2 | ct | 3 | 1000 (delta_t = 0.1) | center, intercept | 50 |
| 3 | ct-irregular | 2 | 500 (intervals uniform on 0.2 to 1.3) | center | 250 |
| 4 | dt-error | 2 | 1000 | center, `error = "diag"` | 250 |
| 5 | ct-error | 2 | 1000 (delta_t = 0.5) | center, `error = "diag"` | 250 |
| 6 | dt-short | 2 | 50 | center; small (`se = "small"`, `bias_correct = TRUE`) | 250 |
| 7 | ct-long | 3 | 1000 (delta_t = 0.4) | center | 100 |
| 8 | dt-error-long | 2 | 4000 | center, `error = "diag"` | 100 |

Conditions 7 and 8 were added to explain flags: 4 times the time span of `ct` and `dt-error`.

R = 500 per condition. A fit that fails or does not converge is a result: no cell gets a new seed. The summary uses
the converged fits and reports the others. Columns `model` and `method` of the summary are the condition and the fit.

## Run

From `.sim/`:

```bash
mkdir -p output/slurm
TIMING=1 sbatch --array=1-6 sim.sh   # replications 1 and 2 of each condition
sbatch --array=1-33 sim.sh           # the full run
bash monitor.sh                      # progress
sbatch sum-layer2.sh                 # after the array: results/layer2-summary.Rds
```

A cell on disk is skipped, so the same `sbatch` line reruns only what is missing.

## Timing run

Job 58792897 (2026-12-16), package 1.1.0, OpenMx 2.23.3, simStateSpace 1.3.0, `docs.sif`. Seconds per fit:

| dt | ct | ct-irregular | dt-error | ct-error | dt-short | Peak memory |
|---|---|---|---|---|---|---|
| 4 | 11 | 1.6 | 1.8 | 3.4 | 0.3 | 377 MB |

About 5 core-hours in all; blocks of 3 to 20 minutes.

## Runs

- Full run: job 58793168, submitted 2026-12-16, `--array=1-23`. The installed 1.1.0 has the same `R/` as 1.1.1.
- Summary: job 58793169, after the array.
- Conditions 7 and 8: job 58794914 (`--array=24-33`); summary of all conditions: job 58794917.
- Results of these runs (1.1.0): the spec, "Results".
- Rerun with 1.1.1: job 58801725 (`--array=1-33`), submitted 2026-12-16; summary: job 58801726, after the array. The cells
  record commit e8a260f, but the code is the local 1.1.1, not yet sent. The cells of 1.1.0 are in `output/layer2-1.1.0/`,
  their summary in `output/layer2-summary-1.1.0.Rds`.
