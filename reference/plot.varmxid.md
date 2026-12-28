# Plot Method for an Object of Class `varmxid`

Plot Method for an Object of Class `varmxid`

## Usage

``` r
# S3 method for class 'varmxid'
plot(
  x,
  level = 0.95,
  setpoint = TRUE,
  intercept = TRUE,
  effects = TRUE,
  obs_intercept = TRUE,
  noise = TRUE,
  error = TRUE,
  se = NULL,
  drop = NULL,
  ncores = NULL,
  ...
)
```

## Arguments

- x:

  Object of class `varmxid`.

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

- drop:

  Optional vector of unique IDs to drop.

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

Displays plots of point estimates and confidence intervals.

## Author

Ivan Jacob Agaloos Pesigan
