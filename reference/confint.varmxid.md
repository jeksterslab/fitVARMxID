# Confidence Intervals for the Parameter Estimates

Confidence Intervals for the Parameter Estimates

## Usage

``` r
# S3 method for class 'varmxid'
confint(
  object,
  parm = NULL,
  level = 0.95,
  setpoint = TRUE,
  intercept = TRUE,
  effects = TRUE,
  obs_intercept = TRUE,
  noise = TRUE,
  error = TRUE,
  se = NULL,
  all = FALSE,
  ncores = NULL,
  ...
)
```

## Arguments

- object:

  Object of class `varmxid`.

- parm:

  Character or integer vector. Names (as in
  [`coef()`](https://rdrr.io/r/stats/coef.html)) or positions of the
  parameters. `NULL` (the default) gives every parameter of the blocks
  selected below.

- level:

  The confidence level, a number between 0 and 1.

- setpoint:

  Logical. Include the `setpoint` vector (\\(\boldsymbol{\mu}\\)), if
  estimated.

- intercept:

  Logical. Include the dynamic `intercept` vector
  (\\(\boldsymbol{\alpha}\\)), if estimated.

- effects:

  Logical. Include the `effects` matrix (\\(\boldsymbol{\beta}\\): the
  transition matrix in DT, the drift matrix in CT), if estimated.

- obs_intercept:

  Logical. Include the `obs_intercept` vector (\\(\boldsymbol{\nu}\\)),
  if estimated.

- noise:

  Logical. Include the `noise` matrix (\\(\boldsymbol{\Psi}\\)), if
  estimated.

- error:

  Logical. Include the `error` matrix (\\(\boldsymbol{\Theta}\\)), if
  estimated.

- se:

  Character string. The sampling covariance matrix: `"model"`, the
  inverse of the information matrix (for the variances and covariances,
  by the delta method), or `"small"`, the small-sample sandwich (see the
  argument `se` of
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md);
  available when the fit has `se = "small"`). `NULL` (the default) uses
  the `se` of the fit.

- all:

  Logical. If `all = FALSE` (the default), return the converged ids
  only. If `all = TRUE`, return every id, in sorted order, with `NA`
  (the same names and dimensions) for the ids that did not converge
  (also when no id converged, which is an error with `all = FALSE`).

- ncores:

  Positive integer. Number of cores to use, capped as in
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).
  Used only for the model-based standard errors of a fit with
  `stable = TRUE`, which are computed numerically; everything else takes
  less time than starting the cores.

- ...:

  Not used: any argument here is an error. For a block switch of
  fitVARMxID 1.0 (`mu`, `alpha`, `beta`, `nu`, `psi`, `theta`) or
  `robust`, removed in 1.1.0, the error names its replacement.

## Value

Returns a list of matrices, named by id, with one row per parameter and
the columns `est` (the estimate), `se` (its standard error), `z` (the
test statistic `est / se`), `p` (its two-sided p-value for a parameter
of zero), and the limits of the Wald interval, named by their
percentages (`2.5%` and `97.5%` for `level = 0.95`). For a variance,
zero is on the boundary of the parameter space: `z` and `p` are not a
valid test of a zero variance. Everything is in the units of the data
(see the section Units of
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)).

## Author

Ivan Jacob Agaloos Pesigan
