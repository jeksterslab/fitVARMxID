# Summary Method for Object of Class `varmxid`

The estimates in long form, one row per parameter (and id), with the
block of each parameter and the observed variables it refers to (see
[`Parameters()`](https://jeksterslab.github.io/fitVARMxID/reference/Parameters.md)).

## Usage

``` r
# S3 method for class 'varmxid'
summary(
  object,
  means = FALSE,
  setpoint = TRUE,
  intercept = TRUE,
  effects = TRUE,
  obs_intercept = TRUE,
  noise = TRUE,
  error = TRUE,
  digits = 4,
  ncores = NULL,
  ...
)
```

## Arguments

- object:

  an object of class `varmxid`.

- means:

  Logical. If `means = TRUE`, the means of the estimates over the
  converged ids (those that are not `NA`), one row per parameter.
  Otherwise, one row per id and parameter.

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

- digits:

  Integer indicating the number of decimal places to display.

- ncores:

  Positive integer. Number of cores to use, capped as in
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).
  Used only for the model-based standard errors of a fit with
  `stable = TRUE`, which are computed numerically; everything else takes
  less time than starting the cores.

- ...:

  Other arguments of
  [`coef.varmxid()`](https://jeksterslab.github.io/fitVARMxID/reference/coef.varmxid.md)
  (`all`, `ncores`); any other argument is an error.

## Value

A data frame of class `summary.varmxid` with the columns `id` (if
`means = FALSE`), `block`, `parameter`, `to`, `from`, and `est`; without
rows when no id converged.

## Author

Ivan Jacob Agaloos Pesigan
