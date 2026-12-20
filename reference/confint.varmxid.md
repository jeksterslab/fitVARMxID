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

  the confidence level required.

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
  inverse of the information matrix, or `"small"`, the small-sample
  sandwich (see the argument `se` of
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md);
  available when the fit has `se = "small"`). `NULL` (the default) uses
  the `se` of the fit.

- all:

  Logical. If `all = FALSE` (the default), return the converged ids
  only. If `all = TRUE`, return every id, in sorted order, with `NA`
  (the same names and dimensions) for the ids that did not converge.

- ncores:

  Positive integer. Number of cores to use, capped as in
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).

- ...:

  Not used: any argument here is an error. For a block switch of
  fitVARMxID 1.0 (`mu`, `alpha`, `beta`, `nu`, `psi`, `theta`) or
  `robust`, removed in 1.1.0, the error names its replacement.

## Value

Returns list of matrices of confidence intervals, named by id.

## Author

Ivan Jacob Agaloos Pesigan
