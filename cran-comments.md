## Release summary

This is a minor update (1.0.6 -> 1.1.1; 1.0.7, 1.0.8, and 1.1.0 were not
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
- No exported function was removed.

## Test environments

(TODO: these are the checks of 1.1.0; run them again for 1.1.1.)

- Local: Linux (x86_64), R 4.6.2.
- win-builder: R-devel (2026-12-09 r91045), R 4.6.2 (release), and R 4.5.3
  (oldrelease).
- R-hub (GitHub Actions, `--as-cran`): Ubuntu (release, next, clang, gcc 16),
  `--run-donttest`, sanitizers (clang-asan, clang-ubsan, gcc-asan), valgrind,
  rchk, alternative BLAS (ATLAS, MKL, BLIS), and compilers (gcc 16, clang 23,
  Debian clang, LTO).
- GitHub Actions: macOS (release), Windows (release, oldrelease, ARM release),
  and Ubuntu (release, devel, oldrelease; x86_64 and ARM).

## R CMD check results

0 errors | 0 warnings | 0 notes

## Reverse dependencies

- metaDyn 1.0.4 (same maintainer) uses the removed argument names, so its
  examples and tests fail with fitVARMxID 1.1.1. The fix is ready: metaDyn 1.1.0,
  on GitHub (https://github.com/jeksterslab/metaDyn), uses the new names and
  requires fitVARMxID (>= 1.1.0), so it can be submitted only after fitVARMxID
  1.1.1 is on CRAN. We will submit it as soon as fitVARMxID 1.1.1 is accepted.
  Its unit tests pass with fitVARMxID 1.1.1 (971 checks, 0 failures).
  (TODO: R CMD check --as-cran of metaDyn 1.0.4 and 1.1.0 with 1.1.1.)
