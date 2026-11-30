# Changelog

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
