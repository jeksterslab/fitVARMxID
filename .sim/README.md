# Layer 2: recovery and coverage

**Answer (2026-12-20, package 1.1.0):** the likelihood is exact and no better solution was found in any checked fit; every one of
the 7,000 cells converged; recovery and coverage are right up to the known small-sample behavior of maximum likelihood. The exception
is a singular `error` covariance matrix (74 of 500 series in `dt-error-full`) or a zero variance (36 of 500 in `dt-error`): standard
errors are too small there, and the package warns. The first run found two problems with `error = "full"`, fixed before this one (spec
`2026-12-20-singular-covariance.md`). Each flag is explained in "Results" of the specs below.

Specs: `2026-12-16-sim-correctness.md` and `2026-12-19-sim-update.md` in `.setup/ai/specs/`. One replication is one series (one id; `dt-panel`: 20), simulated with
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
| 9 | dt-ols | 2 | 50 | center; ols (`method = "ols"`) | 250 |
| 10 | dt-missing | 2 | 500, 20% of the values missing | center | 250 |
| 11 | ct-short | 2 | 100 (intervals uniform on 0.2 to 1.3) | center | 250 |
| 12 | dt-persistent | 2 | 100, eigenvalues of `effects` 0.9 | center; stable (`stable = TRUE`) | 250 |
| 13 | dt-error-full | 2 | 1000 | center, `error = "full"` | 250 |
| 14 | dt-panel | 2 | 100, 20 people with their own parameters | joint (one call); alone (one call per person) | 50 |

Conditions 7 and 8 were added to explain flags: 4 times the time span of `ct` and `dt-error`. The seed of a cell depends on the
position of its condition: add conditions at the end only.

Kalman filter checks (`agree.sh`, replications 1 to 50 of each condition; not for `ols` and `small`, which are other estimators):
-2LL at the estimates from a filter in base R (`fun/kalman.R`, no OpenMx), and the lowest -2LL that `optim()` finds from there.

R = 500 per condition. A fit that fails or does not converge is a result: no cell gets a new seed. The summary uses
the converged fits and reports the others. Columns `model` and `method` of the summary are the condition and the fit.

## Run

From `.sim/`:

```bash
mkdir -p output/slurm
TIMING=1 sbatch --array=1-14 sim.sh   # replications 1 and 2 of each condition
sbatch --array=1-53 sim.sh            # the full run
sbatch --array=1-70 agree.sh          # after it: the Kalman filter checks
CONDITION=13 sbatch --array=6-50 agree.sh   # the other 450 series of dt-error-full
bash monitor.sh                       # progress
sbatch sum-layer2.sh                  # after all: results/layer2-summary.Rds
```

Then `Rscript save-results.R` in the image packs the cells into `results/layer2-replications.Rds`.

A cell on disk is skipped, so the same `sbatch` line reruns only what is missing.

## Timing run

Job 58882489 (2026-12-20), package 1.1.0 (commit 17dddee), OpenMx 2.23.3, simStateSpace 1.3.0, `docs.sif`. Seconds per fit: 0.1 to
0.8 for the short conditions, 1.4 to 5.2 for `ct-irregular`, `dt`, and the conditions with `error`, 10 for `ct` and `ct-long`.
Peak memory 396 MB. About 9 core-hours in all; blocks of 2 to 17 minutes.

## Runs

- Full run: job 58793168, submitted 2026-12-16, `--array=1-23`. The installed 1.1.0 has the same `R/` as 1.1.1.
- Summary: job 58793169, after the array.
- Conditions 7 and 8: job 58794914 (`--array=24-33`); summary of all conditions: job 58794917.
- Results of these runs (1.1.0): the spec, "Results".
- Rerun with 1.1.1: job 58801725 (`--array=1-33`), submitted 2026-12-16; summary: job 58801726, after the array. The cells
  record commit e8a260f, but the code is the local 1.1.1, not yet sent. The cells of 1.1.0 are in `output/layer2-1.1.0/`,
  their summary in `output/layer2-summary-1.1.0.Rds`.
- Rerun with 1.1.0 for CRAN (commit 17dddee) and conditions 9 to 14, submitted 2026-12-20: job 58882508 (`--array=1-53`); Kalman
  filter checks: job 58882509; summary: job 58882510. The cells of 1.1.1 are in `output/layer2-1.1.1/`.
- Final run, with the two fixes: cells 58883296, filter checks 58883297 and 58883298, summary 58883299. The cells record the commit as
  `17dddee+singular-covariance` (set with `COMMIT`): the code was sent after the run. The run before is in `output/layer2-17dddee/`.
