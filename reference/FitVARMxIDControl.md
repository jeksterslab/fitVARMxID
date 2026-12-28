# Fitting Options of FitVARMxID

The function collects the options of
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
that control how each `id` is fitted, not the model that is fitted.
[`Refit()`](https://jeksterslab.github.io/fitVARMxID/reference/Refit.md)
takes the same options.

## Usage

``` r
FitVARMxIDControl(
  seed = NULL,
  tries_explore = 20,
  tries_local = 20,
  max_attempts = 10,
  rescue = TRUE,
  silent = FALSE,
  ncores = NULL,
  scale = TRUE
)
```

## Arguments

- seed:

  Random seed for reproducibility. Each id sets the seed before each of
  its fitting passes, so the fit of an id does not depend on `ncores`.
  It does not depend on the other ids in `data` either, unless the `id`
  needs the peer starts of `rescue`. The caller's random number stream
  is restored on exit.

- tries_explore:

  Integer. Number of extra tries for the wide exploration phase of the
  rescue passes.

- tries_local:

  Integer. Number of extra tries for local polishing in the rescue
  passes and the rescue ladder. Both default to 20 (100 before
  fitVARMxID 1.1.0): in a benchmark, 100 tries recovered about as many
  ids as 20 and took about three times as long. Raise them for an `id`
  that does not converge, for example with
  [`Refit()`](https://jeksterslab.github.io/fitVARMxID/reference/Refit.md).

- max_attempts:

  Integer. Maximum number of remediation attempts after the first
  Hessian computation fails the criteria.

- rescue:

  Logical. If `TRUE` (the default), an `id` that still fails after the
  fitting passes is refitted from the median estimates of the converged
  ids (peer starts), then with the other optimizer. The model of the
  `id` is never changed.

- silent:

  Logical. If `TRUE`, suppresses messages during the model fitting
  stage.

- ncores:

  Positive integer. Number of cores to use. Ids are fitted in parallel,
  one id per worker. `method = "ols"` runs in one process, which is
  faster. `ncores` is capped at the number of ids and at the number of
  cores this R process may use (its CPU affinity, for example a SLURM or
  cgroup allocation, where available; otherwise all detected cores), so
  that workers do not oversubscribe the allocation. With `ncores > 1`,
  OpenMx uses one thread per worker. To avoid nested threading on a
  cluster, also set `OMP_NUM_THREADS=1` and `OPENBLAS_NUM_THREADS=1` (or
  the variable of your BLAS) before starting R. Parallel fitting uses
  forking on Linux and macOS and a socket cluster on Windows. Forked
  workers inherit every setting of the session. Socket workers are new R
  sessions: they get the OpenMx optimizer of the session and one thread,
  but not the kind of random number generator
  ([`RNGkind()`](https://rdrr.io/r/base/Random.html)) or other OpenMx
  options
  ([`OpenMx::mxOption()`](https://rdrr.io/pkg/OpenMx/man/mxOption.html)).
  With the default generator and options, the fits are the same as with
  `ncores = 1`; otherwise, on Windows, set them in the workers' defaults
  or use `ncores = 1`.

- scale:

  Logical. If `TRUE` (the default), each `id` is fitted in internal
  units: its observed variables are divided by their standard deviation
  within the `id` and, with `ct = TRUE`, its `time` by its median time
  interval (both rounded to a power of 2). The model is the same model,
  and the estimates, the standard errors, and `-2LL` are reported in the
  units of the data: only the optimizer works with parameters near 1, so
  that the fit does not depend on the units of the data or of time. The
  units of an `id` do not depend on the other ids, so an `id` is fitted
  the same way alone or with others. `values`, `lbound`, and `ubound`
  are given in the units of the data. The OpenMx models in `model` and
  `output` of the fit are in internal units: use
  [`coef()`](https://rdrr.io/r/stats/coef.html) and
  [`vcov()`](https://rdrr.io/r/stats/vcov.html) (`scale` in the fit
  holds the units of each `id`). The data are not shifted: with
  `center = FALSE` and means far from zero relative to the standard
  deviations, the fit is harder than with `center = TRUE`. If `FALSE`,
  each `id` is fitted in the units of the data, for example to read the
  OpenMx models in these units. `method = "ols"` does not use it. See
  the section Units of
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).

## Value

A list of class `fitvarmxidcontrol` with the elements named by the
arguments.

## See also

Other VAR Functions:
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md),
[`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md),
[`LDL()`](https://jeksterslab.github.io/fitVARMxID/reference/LDL.md),
[`Parameters()`](https://jeksterslab.github.io/fitVARMxID/reference/Parameters.md),
[`Refit()`](https://jeksterslab.github.io/fitVARMxID/reference/Refit.md),
[`Softplus()`](https://jeksterslab.github.io/fitVARMxID/reference/Softplus.md)

## Author

Ivan Jacob Agaloos Pesigan

## Examples

``` r
FitVARMxIDControl(seed = 42, ncores = 2)
#> $seed
#> [1] 42
#> 
#> $tries_explore
#> [1] 20
#> 
#> $tries_local
#> [1] 20
#> 
#> $max_attempts
#> [1] 10
#> 
#> $rescue
#> [1] TRUE
#> 
#> $silent
#> [1] FALSE
#> 
#> $ncores
#> [1] 2
#> 
#> $scale
#> [1] TRUE
#> 
#> attr(,"class")
#> [1] "fitvarmxidcontrol" "list"             
```
