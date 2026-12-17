# Print Method for Object of Class `varmxid`

Print Method for Object of Class `varmxid`

## Usage

``` r
# S3 method for class 'varmxid'
print(
  x,
  means = FALSE,
  setpoint = TRUE,
  intercept = TRUE,
  effects = TRUE,
  obs_intercept = TRUE,
  noise = TRUE,
  error = TRUE,
  digits = 4,
  ...
)
```

## Arguments

- x:

  an object of class `varmxid`.

- means:

  Logical. If `means = TRUE`, return the means over the ids. Otherwise,
  the function returns the estimates of each id.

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

- ...:

  Other arguments of
  [`coef.varmxid()`](https://jeksterslab.github.io/fitVARMxID/reference/coef.varmxid.md)
  (`all`, `ncores`); any other argument is an error.

## Value

Prints means or raw estimates depending on the value of the argument
`means`.

## Author

Ivan Jacob Agaloos Pesigan
