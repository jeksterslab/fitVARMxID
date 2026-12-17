# Changelog

## fitVARMxID 1.1.1

### Major

- The argument names of fitVARMxID 1.0 are removed: the per-matrix
  arguments of
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
  and
  [`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md)
  (`beta_free`, `psi_d_values`, …), the fitting options outside
  `control` (`seed`, `ncores`, …), `robust` and `se = "robust"`, the
  switches `mu`, `alpha`, `beta`, `nu`, `psi`, and `theta` of
  [`coef()`](https://rdrr.io/r/stats/coef.html),
  [`vcov()`](https://rdrr.io/r/stats/vcov.html),
  [`confint()`](https://rdrr.io/r/stats/confint.html),
  [`summary()`](https://rdrr.io/r/base/summary.html),
  [`print()`](https://rdrr.io/r/base/print.html), and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html), and the
  logical `se` of [`vcov()`](https://rdrr.io/r/stats/vcov.html). Each
  one is now an error that names its replacement. Any other unknown
  argument in `...` is an error too; it was ignored by the methods
  before.

### Minor

- Standard errors are more precise for models with measurement error.
  The numerical Hessian of OpenMx now uses a step size of `1e-5` (the
  OpenMx default is `1e-7`) for the fits; the user’s own OpenMx option
  is restored afterwards. Against an independent reference, the errors
  of the standard errors were typically below 3 percent, but reached 8
  to 72 percent in series with an `error` variance estimated close to
  zero; they are now at most .03 percent in all but one of the series
  checked. They can still be imprecise when a variance is estimated very
  close to zero. The estimates and the log-likelihood do not change in
  practice. An id with a nearly singular Hessian (typically, a variance
  estimated as zero) can change between converged and not converged; see
  `var_near_zero`.
- `converged(fit, details = TRUE)$var_near_zero` names the variances of
  `noise` and `error` estimated at or below `1e-4` (was `1e-6`, which
  missed most variances estimated as zero). The help page of
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
  says what this means for the standard errors.
  [`converged()`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)
  itself does not change.
- Error messages and help for `method = "ols"` use the new argument
  names.

### Patch

- Requires `OpenMx (>= 2.23.3)`. Earlier CRAN versions of OpenMx
  computed the discretized process noise covariance matrix of
  continuous-time state space models with the drift matrix transposed,
  so fits with `ct = TRUE` and a drift matrix that is not symmetric were
  wrong. Fit such models again with the new version. Discrete-time fits
  are not affected.

## fitVARMxID 1.1.0

### Major

- New argument names in
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
  and
  [`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md).
  The model is described by blocks with role names: `setpoint` (mu),
  `intercept` (alpha), `effects` (beta), `noise` (psi), `obs_intercept`
  (nu), `error` (theta), `init_mean` (mu0), and `init_cov` (sigma0). The
  structure arguments `noise = c("full", "diag")`,
  `error = c("none", "diag", "full")`, and
  `initial = c("stationary", "diffuse", "values", "free")` replace the
  switches, and the named lists `free`, `values`, `lbound`, `ubound`,
  and `equal` replace the per-matrix arguments (`beta_free`,
  `psi_d_values`, `mu0_fixed`, …). Values of the covariance blocks are
  given on the covariance scale.
- New function
  [`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)
  holds the fitting options (`seed`, `tries_explore`, `tries_local`,
  `max_attempts`, `rescue`, `silent`, `ncores`), passed with `control`.
- The old arguments still work in this release, with one deprecation
  warning per call that names each replacement, and give the same fit as
  1.0.8. Old and new names for the same block in one call are an error.
  The old arguments will be removed in the next release.
- Failed ids no longer stop the call. Each id is checked before the fit
  (fewer than `k + 2` complete time points, a constant or all-missing
  observed variable, and, with `ct = TRUE`, missing, duplicated, or
  decreasing `time`); ids that fail the checks are skipped. An error
  while an id is built or fitted marks that id only. Skipped and failed
  ids stay in `output` (`NULL`) and `converged` (`FALSE`), so the output
  is aligned with the ids in the data. One warning at the end of the
  call counts them by reason.
- New element `diagnostics` of the fitted object, one row per id (status
  code, `-2LL`, largest absolute gradient, positive definite Hessian,
  parameters and variances at bounds, smallest eigenvalues of `noise`
  and `error`, stationarity, the fitting step, time, and the reason an
  id did not converge). `converged(fit, details = TRUE)` returns it, and
  [`summary()`](https://rdrr.io/r/base/summary.html) lists the ids that
  did not converge with their reason.
- Rescue ladder (`FitVARMxIDControl(rescue = TRUE)`, the default): ids
  that still fail after the two rescue passes, and are not at a boundary
  solution, are fitted again from the median estimates of the converged
  ids, then with the other optimizer (SLSQP or CSOLNP). Ids that
  converge on the first passes are unchanged.
- New function
  [`Refit()`](https://jeksterslab.github.io/fitVARMxID/reference/Refit.md):
  fits chosen ids (by default, those that did not converge) again with
  new fitting options or starting values and merges them into the fitted
  object.
- New argument `stable = FALSE`. With `stable = TRUE`, every trial value
  of `effects` is stable (discrete time: the reparameterization of
  Ansley and Kohn; continuous time: a Lyapunov form; diagonal or
  triangular patterns: a closed form).
  [`coef()`](https://rdrr.io/r/stats/coef.html) and
  [`vcov()`](https://rdrr.io/r/stats/vcov.html) report `effects` as
  usual. With `initial = "stationary"` (the default), estimates are
  already stable in practice; `stable = TRUE` matters mainly with
  `initial = "diffuse"`, `"values"`, or `"free"`.
- `se = c("model", "small")` replaces `robust`. `se = "small"`, for
  discrete-time models without measurement error, gives the small-sample
  (HC3-type) sandwich of the intercept (or setpoint) and `effects` from
  the least squares regression. In a simulation (k = 2 and 3, T from 20
  to 150), its standard errors were close to the empirical standard
  deviations (ratio .98 to 1.08; Wald coverage .91 to .95), while the
  model-based ones were too small at T = 20 (.81 to .88).
- `robust = TRUE` and `se = "robust"` are deprecated and use
  `se = "model"` with a warning: with a single time series the OpenMx
  sandwich has one independent unit, and its standard errors were far
  too small in the same simulation (ratio .37 to .72, coverage .50 to
  .77, even at T = 150).
- New argument `bias_correct = FALSE`. With `TRUE`, for the same models
  as `se = "small"`, [`coef()`](https://rdrr.io/r/stats/coef.html)
  returns `effects` corrected for the small-sample bias of the least
  squares estimate (Nicholls and Pope, 1988; Pope, 1990), and `NA` for
  ids whose estimate is not stable
  (`converged(fit, details = TRUE)$bias_corrected`). In the simulation,
  the correction removed 50 to 100 percent of the bias.
- The methods [`vcov()`](https://rdrr.io/r/stats/vcov.html),
  [`confint()`](https://rdrr.io/r/stats/confint.html), and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) take
  `se = c("model", "small")` (default: the `se` of the fit); the logical
  `se` of [`vcov()`](https://rdrr.io/r/stats/vcov.html) is now `sqrt`.
  The block switches of the methods use the role names (`effects`,
  `noise`, …). The old switches, `robust`, and a logical `se` work in
  this release with a deprecation warning.
- [`summary()`](https://rdrr.io/r/base/summary.html) gives the columns
  `block`, `to`, and `from`.

### Minor

- `tries_explore` and `tries_local` default to 20 (were 100). In a
  benchmark, the rescue step ran mainly in continuous-time ids with
  short series; with 20 tries the converged ids were nearly the same
  (net 2 fewer of 189) and the time of the rescue step fell by 65
  percent.
  [`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)
  raises them.
- Documentation: `initial = "diffuse"` fixes the initial mean at zero
  and the initial covariance at the identity matrix (the help said
  “diffuse”; results unchanged). New section “Convergence and failed
  ids” in the help of
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).
  The vignettes use
  [`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)
  and show
  [`converged()`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md).
- Internal: no [`return()`](https://rdrr.io/r/base/function.html); every
  argument named; tests write only to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html) and skip long fits
  on CRAN.

## fitVARMxID 1.0.8

### Patch

- Documentation: page ranges in the references of
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
  use ASCII hyphens (the en dashes failed the non-ASCII check).
- Tests: the test of the number of cores no longer fails on Windows,
  where
  [`parallel::mcaffinity()`](https://rdrr.io/r/parallel/mcaffinity.html)
  does not exist.

## fitVARMxID 1.0.7

### Patch

- A fit that ends at a boundary solution skips the two rescue passes,
  which cannot move it: an accepted status, a finite `-2LL`, the
  gradient of every parameter off its bounds below `1e-2`, and at least
  one parameter at a bound that is not an allowed one and that the
  rescue passes cannot widen (a bound they would move by less than the
  bound tolerance, a protected zero lower bound, or an excluded
  parameter), with its gradient pointing out of the admissible region.
  Bounds that the rescue passes can widen, such as bounds set by the
  user, still get the rescue passes. The typical case is a
  continuous-time drift diagonal at its upper bound (`-1e-10`): the data
  look non-stationary for that id. Such a fit is still reported as not
  converged; its estimates are the constrained maximum and its standard
  errors are not valid. New column `boundary` in the element `fitting`.
  Converged fits are unchanged.

- [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md),
  [`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md),
  and the [`summary()`](https://rdrr.io/r/base/summary.html),
  [`coef()`](https://rdrr.io/r/stats/coef.html), and
  [`vcov()`](https://rdrr.io/r/stats/vcov.html) methods stop with a
  clear message when OpenMx is loaded but not attached (for example,
  [`fitVARMxID::FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
  without
  [`library(fitVARMxID)`](https://github.com/jeksterslab/fitVARMxID)):
  OpenMx evaluates the covariance algebras
  ([`mxRobustLog()`](https://rdrr.io/pkg/OpenMx/man/mxAlgebra.html))
  from the search path, so these calls failed later with
  `could not find function "mxRobustLog"`.

- The convergence check also accepts a fit whose largest absolute
  gradient is above `1e-2` when the improvement in `-2LL` that a Newton
  step would still make is below `1e-4` (mxHelper 0.0.4). Fits with a
  variable of near-zero variance no longer go through needless rescue
  passes and are no longer flagged as not converged at the optimum.

- The element `fitting` of the fitted object has a new column
  `criterion`: the test that accepted each fit (`"gradient"` or
  `"newton"`).

## fitVARMxID 1.0.6.9003

### Minor

- New argument `start` in
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
  and
  [`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md).
  With `start = "data"` (the new default), each id starts from estimates
  computed from its own data (least squares for `beta`, `alpha`, and
  `psi`; person means for `mu`; corrected Yule-Walker estimates when
  `theta` is estimated; the implied drift and diffusion matrices when
  `ct = TRUE`), and the fit starts with
  [`mxRun()`](https://rdrr.io/pkg/OpenMx/man/mxRun.html), followed only
  if needed by a short
  [`mxTryHard()`](https://rdrr.io/pkg/OpenMx/man/mxTryHard.html) and the
  rescue passes. Fits are faster and reach the same optimum.
  `start = "default"` gives the earlier starting values and passes.
  Values given in `*_values` are never replaced.
- New argument `method` in
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
  and
  [`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md).
  `method = "ols"` estimates the discrete-time model without measurement
  error in closed form (least squares, or iterated feasible GLS when
  elements of `beta` are fixed), which is maximum likelihood conditional
  on the first observation, with model-based and robust (sandwich)
  sampling covariance matrices.
  [`coef()`](https://rdrr.io/r/stats/coef.html),
  [`vcov()`](https://rdrr.io/r/stats/vcov.html),
  [`confint()`](https://rdrr.io/r/stats/confint.html),
  [`summary()`](https://rdrr.io/r/base/summary.html), and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) work as with
  `method = "ml"` (the default).
- The fitted object has a new element `fitting`: for each id, the
  fitting pass that ended the fit and the time in seconds.

## fitVARMxID 1.0.6.9002

### Patch

- Internal: one dispatcher for serial, forked, and PSOCK parallel
  fitting replaces the duplicated branches; each id’s fitting passes
  (first fit, two rescue passes, robust covariance matrix) run in one
  worker, so a slow id no longer holds up the other ids between passes.
  Results are unchanged.
- Tests: the LDL, Softplus, dispatcher, and model-building tests also
  run on CRAN.

## fitVARMxID 1.0.6.9001

### Patch

- Documentation: the README, the vignettes, and the description cite
  OpenMx with the current keys of the reference library
  (`Neale-Hunter-Pritikin-etal-2016`, `Hunter-2018`); the old keys left
  these references out.
- Bug fix: with `robust = TRUE`,
  [`vcov()`](https://rdrr.io/r/stats/vcov.html),
  [`confint()`](https://rdrr.io/r/stats/confint.html), and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) paired the
  robust covariance matrices with the converged fits by position, so one
  id that did not converge shifted the robust standard errors of every
  later id. They are now paired by id.
- An error while fitting one id (for example, a fit that is not finite
  at the start values) no longer stops the whole call: that id is
  reported as not converged and the other ids are fitted.
- [`vcov()`](https://rdrr.io/r/stats/vcov.html) with `robust = TRUE`
  returns an `NA` matrix with a warning for an id whose robust
  covariance matrix cannot be computed.
- [`coef()`](https://rdrr.io/r/stats/coef.html) and
  [`vcov()`](https://rdrr.io/r/stats/vcov.html) stop with an informative
  error when no id converged.
- Parameters are selected by exact name: `mu = TRUE` no longer selects
  `mu0`. The initial conditions `mu0` and `sigma0` are not reported.
- `seed` gives the same fits for any `ncores`: each id sets the seed
  before each of its fitting passes. The caller’s random number stream
  is restored on exit.
- Fixed the parallel branches for Windows (PSOCK clusters) in
  [`vcov()`](https://rdrr.io/r/stats/vcov.html) and
  [`confint()`](https://rdrr.io/r/stats/confint.html).
- `ncores` is capped at the cores the R process may use (its CPU
  affinity, for example a SLURM allocation), not all the cores of the
  machine, so parallel fitting does not oversubscribe a cluster
  allocation.
- Silent fits (`silent = TRUE`) no longer print OpenMx progress.
- Declared `graphics`, `parallel`, and `utils` in `Imports`.

## fitVARMxID 1.0.6

CRAN release: 2026-09-05

### Patch

- Improved convergence assessment and Hessian-rescue behavior, including
  more robust selection of the best candidate fit.
- Treats lower-bound solutions for softplus covariance-diagonal
  parameters as admissible rather than automatically classifying them as
  convergence failures.
- Hardened parameter-bound detection, nudging, and bound relaxation.

## fitVARMxID 1.0.5

CRAN release: 2026-08-02

### Patch

- Added [`confint()`](https://rdrr.io/r/stats/confint.html) and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) methods.
- Added the
  [`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md)
  function.

## fitVARMxID 1.0.3

CRAN release: 2026-03-31

### Patch

- Edits to documentation.

## fitVARMxID 1.0.2

CRAN release: 2026-02-27

### Patch

- Initial CRAN release.

## fitVARMxID 1.0.1

### Patch

- Initial CRAN submission.
