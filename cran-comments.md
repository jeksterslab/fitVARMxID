## Release summary

This is a minor update (1.0.8 -> 1.1.0).

- New argument names in `FitVARMxID()` and `FitVARMxIDSave()` (blocks with
  role names; the lists `free`, `values`, `lbound`, `ubound`, and `equal`) and
  the new function `FitVARMxIDControl()`. The old arguments still work in this
  release with a deprecation warning and give the same fit.
- Failed ids no longer stop the call; new element `diagnostics`; new function
  `Refit()`.
- New options `stable`, `se = "small"`, and `bias_correct`.
- `robust = TRUE` (the OpenMx sandwich) is deprecated: its standard errors are
  too small with a single time series.
- No exported function was removed.

## Test environments

<!-- To fill in after the checks. -->

- Linux (x86_64, Apptainer image), R release: `R CMD check --as-cran`:
- win-builder, Windows: R-devel, R-release, R-oldrelease:
- R-hub (GitHub Actions):

## R CMD check results

<!-- To fill in after the checks. -->

## Reverse dependencies

<!-- To fill in: metaDyn, checked against 1.0.8 and 1.1.0. -->
