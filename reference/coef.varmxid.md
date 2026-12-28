# Parameter Estimates

Parameter Estimates

## Usage

``` r
# S3 method for class 'varmxid'
coef(
  object,
  setpoint = TRUE,
  intercept = TRUE,
  effects = TRUE,
  obs_intercept = TRUE,
  noise = TRUE,
  error = TRUE,
  all = FALSE,
  ncores = NULL,
  ...
)
```

## Arguments

- object:

  Object of class `varmxid`.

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

Returns a list of vectors of parameter estimates, named by id. For a fit
with `bias_correct = TRUE`, `effects` are the corrected estimates.

## Author

Ivan Jacob Agaloos Pesigan
