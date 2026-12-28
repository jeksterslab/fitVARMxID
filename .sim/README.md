# Layer 2: recovery and coverage

**Answer (2026-12-27, package 1.1.0, commit b0be7d1):** the likelihood is exact and no better solution was found in any checked fit;
every one of the 7,000 cells converged; recovery and coverage are right up to the known small-sample behavior of maximum likelihood.
The exception is a singular `error` covariance matrix (64 of 500 series in `dt-error-full`) or a zero variance (30 of 500 in
`dt-error`): standard errors are too small there, and the package warns. Two problems with `error = "full"` that an earlier run found
were fixed before (spec `2026-12-20-singular-covariance.md`). Each flag is explained in "Results" of the specs below.

**Against the runs before.** The code of this run chooses the step of the numerical Hessian for each series (spec
`2026-12-26-hessian-step`). No series changed between converged and not converged, and the same 116 of the 234 parameter rows are
flagged as in the run of `0e83d90`.

- `0e83d90`: its fixed step was too large for `ct` with `intercept`, where 15 of 500 series had
  standard errors of the first row of `effects` 2 to 5% too small. They are corrected here (by up to 5.6%). In `dt` with `intercept`
  standard errors move by at most 0.3%; in every other fit by less than 0.01%. Estimates differ by at most 5e-4 standard errors.
- `17dddee+singular-covariance` (before `scale`; the table `change` of the summary): the standard errors of `effects` in `ct` agree
  within 0.004%. Outside `dt-error` and `dt-error-full`, estimates differ by at most 0.005 standard errors and standard errors by at
  most 0.3%. In `dt-error` (9 series) and `dt-error-full` (7 series), where a variance is at or near 0, standard errors differ by more
  than 1%: the package now restarts a variance on a plateau.

The prediction of the spec holds: no standard error of `effects` in `ct` differs by more than 0.1% from the run before `scale`, and
estimates are within 0.01 standard errors outside the conditions with `error`.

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

`sum-layer2.R` compares with the run before `scale`: first `tar -xzf layer2-singular-covariance.tar.gz` in `output/`.

Then `Rscript save-results.R` in the image packs the cells into `results/layer2-replications.Rds`.

For code that is not in `.library`: `export LIB=<library> COMMIT=<commit>` before the `sbatch` lines (the scripts stop on a library
whose `FitVARMxID()` still has `initial = "free"`).

A cell on disk is skipped, so the same `sbatch` line reruns only what is missing.

## Timing run

Job 59166744 (2026-12-27), package 1.1.0 (commit b0be7d1), OpenMx 2.23.3, simStateSpace 1.3.0, `docs.sif`. 14 of 14 elements in 8
to 61 seconds, 28 cells, none crashed; peak memory 401 MB.

## Runs

- Layer 1: jobs 59166749 to 59166752 (2026-12-27; likelihood, plateau, reference, scale), all pass; the reference is not re-recorded.
- Cells: job 59166784 (2026-12-27, `--array=1-53`), commit b0be7d1 (`COMMIT`; the library with `LIB`), the versions of the timing
  run. 53 of 53 elements, 7,000 of 7,000 cells, in blocks of 2 to 20 minutes; peak memory 390 MB.
- Kalman filter checks: jobs 59166785 (`--array=1-70`) and 59166786 (`CONDITION=13`, `--array=6-50`).
- Summary: job 59166787. `save-results.R`: job 59167699; the packed cells reproduce the summary.
- Seconds per fit (median): 0.04 to 0.6 for the short conditions, 1.3 to 5.4 for `ct-irregular`, `dt`, and the conditions with
  `error`, 11 for `ct` and 11.6 for `ct-long`. The longest fit took 103 seconds (`dt-error-full`). About 10 core-hours in all.
- The cells of the runs before are in `output/`, one folder or archive per run, named by commit or version. Their jobs are in the
  history of this file in the private repository.

# Layer 3: the units of the data and of time

Does the answer of `FitVARMxID()` depend on the units? Spec: `2026-12-21-scale-evidence.md` (part B) in `.setup/ai/specs/`; the predictions
there were written before the timing run. The results are under "Full run" below. One replication is one series, written in 8 units and fitted by 3 arms:
`scaled` (`scale = TRUE`), `data` (`scale = FALSE`), and `fixed` (`scale = FALSE` with the old upper bound 650 of the variances).

| taskid | Condition | T | Units |
|---|---|---|---|
| 1 | dt-units | 200 | data x 0.001, 0.03, 1, 30, 100, 1000; y1 x 30, 1000 |
| 2 | dt-error-units | 1000 | the same |
| 3 | ct-units | 200 (intervals uniform on 0.2 to 1.3) | time x 0.001, 1/60, 1, 24, 60, 1440, 3600; time x 60 with data x 100 |

The reference of a series is the lowest -2LL that the base R filter finds, with standard errors from its Hessian (`fun/reference.R`); OpenMx
is not used. A fit is usable if it converged, its -2LL is within 0.01, and its standard errors are within 5%. A fit is killed after 300 seconds.
The settings are in `sim-args-units.R`.

`.library` must hold the code with `scale` (the job stops if not), or set `LIB` to a library that does. From `.sim/`:

```bash
mkdir -p output/slurm
TIMING=1 sbatch --array=1-3 --time=03:00:00 sim-units.sh   # replications 1 and 2 of each model
sbatch --array=1-175%60 sim-units.sh        # the full run
bash monitor.sh                             # progress
sbatch sum-units.sh                         # after it: results/units-summary.Rds
```

For the timing run: `sbatch sum-units.sh output/units-timing output/units-timing.Rds`. Set the block size, the memory, and the time limit from
it before the full run.

### Timing run

Job 59166745 (2026-12-27), commit b0be7d1, package 1.1.0, OpenMx 2.23.3, simStateSpace 1.3.0, `docs.sif`. All 6 cells complete; no
fit crashed. Minutes per replication: 5.5 (`dt-units`), 21.9 (`dt-error-units`), 10.4 (`ct-units`). `scaled` takes 0.4 to 1.8 s in
every unit. The time is in `data` and `fixed` in the large units: 7 of the 144 fits reach the limit of 300 s (4 in `dt-error-units`,
3 in `ct-units`). Peak memory 0.64 GB.

Block sizes 8, 2, and 4: 25 + 100 + 50 = 175 array elements of 6 to 60 minutes in the full run. If every slow unit reaches the limit, a
block takes at most 4 hours: 08:00:00 and 3G stay. The full run writes all 600 cells again; the 6 cells in `output/units-timing/`
stay there as the record of the timing run.

### Full run

Job 59167475 (2026-12-27, `--array=1-175%60`), commit b0be7d1 (`COMMIT`; the library with `LIB`), the same versions as the timing
run. 175 of 175 elements completed, 600 of 600 cells, no fit crashed or stopped with an error; 117 core-hours. Summary: job 59167476,
`results/units-summary.Rds` (the summary, the checks, and every fit). Every number of this section is of this run, unless it says
otherwise. The cells of the runs before are in `output/`, one archive per run (`units-0e83d90.tar.gz`, `units-1575b41.tar.gz`,
`units-92a039a.tar.gz`).

**The answer.** With `scale = TRUE` the answer does not depend on the units: in all 24 units the same series are usable, 200 of 200 for
`dt-units`, `ct-units`, and `dt-error-units`, in 0.4 to 1.7 seconds (median), within 10% of the time at unit scale.
With `scale = FALSE` it does: the fit is usable near unit scale, and often fails or takes minutes when the data are 100 to 1000 times larger, when
one variable is 30 times larger than the other (`dt-error-units`), or when a time unit is 1440 or more (52% and 33% usable). With the fixed bound of 650 it
fails from data x 30 on, at the bound. The prediction for `scaled` holds in every cell, so the decision rule of the spec is met.

Usable %, false convergence % (converged, but a wrong -2LL or wrong standard errors), no result % (no convergence or the limit), and median
seconds; 200 series per row. A fit at the limit counts as 300 seconds.

| Model | Unit | `scaled` usable | false | none | s | `data` usable | false | none | s | `fixed` usable | false | none | s |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `dt-units` | data x 0.001 | 100 | 0 | 0 | 0.42 | 100 | 0 | 0 | 0.75 | 100 | 0 | 0 | 0.75 |
| | data x 0.03 | 100 | 0 | 0 | 0.42 | 100 | 0 | 0 | 0.42 | 100 | 0 | 0 | 0.42 |
| | x 1 | 100 | 0 | 0 | 0.42 | 100 | 0 | 0 | 0.42 | 100 | 0 | 0 | 0.42 |
| | data x 30 | 100 | 0 | 0 | 0.42 | 100 | 0 | 0 | 0.50 | 0 | 0 | 100 | 0.84 |
| | data x 100 | 100 | 0 | 0 | 0.42 | 99 | 1 | 0 | 0.45 | 0 | 0 | 100 | 0.83 |
| | data x 1000 | 100 | 0 | 0 | 0.42 | 0 | 0 | 100 | 12.2 | 0 | 0 | 100 | 124 |
| | y1 x 30 | 100 | 0 | 0 | 0.42 | 99.5 | 0 | 0.5 | 5.82 | 0 | 0 | 100 | 45.7 |
| | y1 x 1000 | 100 | 0 | 0 | 0.42 | 0 | 0 | 100 | 26.6 | 0 | 0 | 100 | 103 |
| `dt-error-units` | data x 0.001 | 100 | 0 | 0 | 1.71 | 90 | 0 | 10 | 4.39 | 90 | 0 | 10 | 4.36 |
| | data x 0.03 | 100 | 0 | 0 | 1.68 | 100 | 0 | 0 | 1.69 | 100 | 0 | 0 | 1.68 |
| | x 1 | 100 | 0 | 0 | 1.68 | 100 | 0 | 0 | 1.66 | 100 | 0 | 0 | 1.67 |
| | data x 30 | 100 | 0 | 0 | 1.62 | 99 | 1 | 0 | 2.84 | 0.5 | 0 | 99.5 | 3.70 |
| | data x 100 | 100 | 0 | 0 | 1.64 | 20 | 29 | 51 | 48.4 | 0 | 0 | 100 | 3.09 |
| | data x 1000 | 100 | 0 | 0 | 1.64 | 0 | 0 | 100 | 115 | 0 | 0 | 100 | 300 |
| | y1 x 30 | 100 | 0 | 0 | 1.66 | 3 | 0.5 | 96.5 | 135 | 0 | 0 | 100 | 216 |
| | y1 x 1000 | 100 | 0 | 0 | 1.65 | 0 | 0 | 100 | 105 | 0 | 0 | 100 | 300 |
| `ct-units` | time x 0.001 | 100 | 0 | 0 | 0.74 | 100 | 0 | 0 | 1.58 | 0 | 0 | 100 | 1.85 |
| | time x 1/60 | 100 | 0 | 0 | 0.73 | 100 | 0 | 0 | 1.00 | 100 | 0 | 0 | 1.02 |
| | x 1 | 100 | 0 | 0 | 0.73 | 100 | 0 | 0 | 0.73 | 100 | 0 | 0 | 0.73 |
| | time x 24 | 100 | 0 | 0 | 0.73 | 100 | 0 | 0 | 0.87 | 100 | 0 | 0 | 0.87 |
| | time x 60 | 100 | 0 | 0 | 0.73 | 100 | 0 | 0 | 0.89 | 100 | 0 | 0 | 0.89 |
| | time x 1440 | 100 | 0 | 0 | 0.73 | 51.5 | 2.5 | 46 | 2.73 | 51 | 11 | 38 | 2.43 |
| | time x 3600 | 100 | 0 | 0 | 0.74 | 33 | 1 | 66 | 107 | 33.5 | 3 | 63.5 | 211 |
| | time x 60, data x 100 | 100 | 0 | 0 | 0.75 | 100 | 0 | 0 | 1.37 | 100 | 0 | 0 | 1.37 |

Among the usable fits of `scaled`, the largest |log ratio| of a standard error to the reference is 7.7e-6 (`ct-units`), 1.0e-4 (`dt-units`),
and 8.2e-4 (`dt-error-units`); the largest distance of an estimate is 6.7e-4 standard errors. Boundary series: 11 of 200 in
`dt-error-units` (usable there means converged with the right -2LL), none in the other models. Monte Carlo standard error of a rate: at
most 3.5 points.

In the first run (commit 92a039a), `scaled` missed one series in every unit, replication 86 of `dt-error-units`: a variance stayed at
its start at the floor. The package now fits such a variance once more from a positive value (spec `2026-12-23-plateau-restart`), and
the series is usable in every unit here.

**Against the predictions of this rerun** (specs `2026-12-26-hessian-step`, check 4, and `2026-12-25-rerun`, written before the runs).

- `scaled`: 200 of 200 usable in all 24 units, seconds within 10% of unit scale: holds (the largest gap is 3.0%).
- `data` and `fixed`: each rate within 7 points of the table of the run before (`0e83d90`): holds in 22 of 24 units (the largest
  difference is 0.5 points) and **misses in `ct-units` at time x 1440 and x 3600**, where more fits are usable now:

| Unit | Arm | Usable % `0e83d90` | Usable % now | Wrong -2LL % `0e83d90` | now | Seconds `0e83d90` | now |
|---|---|---|---|---|---|---|---|
| time x 1440 | `data` | 2 | 51.5 | 8.5 | 2.5 | 271 | 2.73 |
| | `fixed` | 2 | 51 | 19.5 | 11 | 276 | 2.43 |
| time x 3600 | `data` | 0 | 33 | 4 | 1 | 300 | 107 |
| | `fixed` | 0 | 33.5 | 8 | 3 | 300 | 211 |

The cause is most likely the step of the numerical derivatives, the only change of the fitting code between the two runs. It is now
chosen for each series, and the gradient of the optimizer uses it too. In these units `effects` is within about 0.001 of instability,
and the step before (1e-5, an offset of up to 0.01) crossed it. The rule gives 1e-7, its smallest value, for nearly all of these
series. At x 3600 this is still larger than a fifth of the distance to instability, which the rule asks for. No run with only the
step changed was made on these cells. The conclusion stays: with `scale = FALSE` about half (x 1440) to two thirds (x 3600) of these fits
fail.

**Against the predictions of the design** (spec `2026-12-21-scale-evidence.md`).

| Arm | Prediction | Result |
|---|---|---|
| `scaled` | `dt`, `ct`: at most 2 of 200 not usable in every cell, seconds within 10% of unit scale; `dt-error`: the rates of unit scale | Holds in all 24 cells: 0 of 200 not usable |
| `data` | as `scaled` at unit scale | Holds |
| | data x 30, time x 60: usable, up to a few times slower | Holds: 99 to 100% usable, 1.2 to 1.7 times slower |
| | only y1 x 30: usable after the rescue passes, over 10 times slower | Holds for `dt` (99.5%, 14 times slower). Misses for `dt-error`: 3% usable |
| | data or y1 x 1000, time x 3600: mostly not usable | Holds: 0% usable at x 1000, 33% at time x 3600 |
| | (no prediction) | data x 100: 99% (`dt`), 20% (`dt-error`). Time x 1440: 51.5%. Data x 0.001: 100% (`dt`), 90% (`dt-error`) |
| `fixed` | `ct` as `data`, except time x 0.001: not usable | Holds: 0% at time x 0.001 |
| | `dt`, `dt-error` from data x 30 on, also only y1: mostly not usable, at the bound | Holds: 0 to 0.5% usable |

**Checks of the summary.** All four pass.

- Unit x 1: no fit at unit scale is not usable, in any arm. The reported -2LL of `scaled` and `data` is identical in 547 series and
  differs by at most a relative 2.9e-10 in the other 53.
- `scaled`: the usable series are the same in every unit of a model (all 200).
- The -2LL of the filter and the reported `minus2ll` agree to a relative 4.4e-14 (limit 1e-8).
- The prediction for `scaled` (usable, and seconds within 10% of unit scale) holds in all 24 units.

One failed fit of each class was rerun from its seed in the first run (job 58960213, commit 92a039a) and gave the same class, step,
-2LL, estimates, and standard errors as its cell; this was not repeated.

18 error logs of the full run are not empty: messages of fits of `ct-units` (singular `solve()`, status RED), counted above as fits with no
result.
