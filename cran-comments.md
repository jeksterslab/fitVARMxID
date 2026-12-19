## Release summary

This is a minor update (1.0.6 -> 1.1.0; 1.0.7 and 1.0.8 were not
submitted to CRAN).

- New argument names in `FitVARMxID()` and `FitVARMxIDSave()` (blocks with
  role names; the lists `free`, `values`, `lbound`, `ubound`, and `equal`) and
  the new function `FitVARMxIDControl()`. The old arguments are removed: each
  is an error that names its replacement.
- Failed ids no longer stop the call; new element `diagnostics`; new function
  `Refit()`.
- New options `stable`, `se = "small"`, and `bias_correct`.
- `robust = TRUE` (the OpenMx sandwich) is removed: its standard errors are
  too small with a single time series.
- Requires OpenMx (>= 2.23.3), which fixes the continuous-time state space
  models with a drift matrix that is not symmetric.
- Requires simStateSpace (>= 1.3.0; same maintainer) and, as simStateSpace does,
  R (>= 4.3.0).
- No exported function was removed.

## Test environments

(TODO: drop Remotes from DESCRIPTION once simStateSpace 1.3.0 is on CRAN.)

(TODO: the R-hub and GitHub Actions checks below are of the same code before its
version number was changed; run them again for the final tarball.)

- win-builder: TODO for 1.1.0 (R-devel, R-release, R-oldrelease).
- R-hub (GitHub Actions, `--as-cran`, 2026-12-19): ubuntu-release, ubuntu-next,
  ubuntu-clang, ubuntu-gcc16, nosuggests, donttest, atlas, blis, mkl, gcc16,
  clang23, debian-clang, lto, nold, vnu: Status: OK. The package has no compiled
  code, so the sanitizers, valgrind, and rchk were not run.
- GitHub Actions (`--as-cran`, 2026-12-19): macOS (R 4.6.2), Windows (R 4.6.2,
  also on ARM, and R 4.5.3), and Ubuntu (R-devel and R 4.6.2, also on ARM, and
  R 4.5.3): Status: OK.

## R CMD check results

0 errors | 0 warnings | 0 notes

## Reverse dependencies

metaDyn is the only reverse dependency on CRAN.

- metaDyn 1.0.4 (same maintainer) uses the removed argument names, so its
  examples and tests fail with fitVARMxID 1.1.0. The fix is ready: metaDyn 1.2.0,
  on GitHub (https://github.com/jeksterslab/metaDyn), uses the new names and
  requires fitVARMxID (>= 1.1.0), so it can be submitted only after fitVARMxID
  1.1.0 is on CRAN. We will submit it as soon as fitVARMxID 1.1.0 is accepted.
  (TODO: metaDyn 1.2.0 must be public; R CMD check --as-cran of metaDyn 1.0.4
  and 1.2.0 with 1.1.0.)
