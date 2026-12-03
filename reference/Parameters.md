# Parameter Lookup of a FitVARMxID Fit

The function returns, for each reported parameter of a fit (the names of
[coef()](https://jeksterslab.github.io/fitVARMxID/reference/coef.varmxid.md)),
its block and the observed variables it refers to. Use it to join or
relabel the output of
[coef()](https://jeksterslab.github.io/fitVARMxID/reference/coef.varmxid.md)
and
[vcov()](https://jeksterslab.github.io/fitVARMxID/reference/vcov.varmxid.md).

## Usage

``` r
Parameters(object)
```

## Arguments

- object:

  Object of class `varmxid`.

## Value

A data frame with one row per parameter and the columns `parameter`,
`block`, `to`, and `from`.

## Details

Parameter names stay Greek (`beta[1,2]`), as in the model. For
`effects`, `beta[i,j]` is row `i` (`to`, the variable at `t`) and column
`j` (`from`, the variable at `t - 1`); in continuous time, the drift
from `from` to `to`. Vectors (`setpoint`, `intercept`, `obs_intercept`)
have `to` only. Covariances (`noise`, `error`) name the two variables;
they are symmetric, not directional.

## See also

Other VAR Functions:
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md),
[`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md),
[`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md),
[`LDL()`](https://jeksterslab.github.io/fitVARMxID/reference/LDL.md),
[`Refit()`](https://jeksterslab.github.io/fitVARMxID/reference/Refit.md),
[`Softplus()`](https://jeksterslab.github.io/fitVARMxID/reference/Softplus.md)

## Author

Ivan Jacob Agaloos Pesigan

## Examples

``` r
# \donttest{
library(fitVARMxID)
data <- simStateSpace::SimSSMVARFixed(
  n = 2, time = 50, mu0 = c(0, 0), sigma0_l = diag(2),
  alpha = c(0, 0), beta = 0.3 * diag(2), psi_l = 0.3 * diag(2)
)
fit <- FitVARMxID(
  data = as.data.frame(data),
  observed = c("y1", "y2"),
  id = "id",
  control = FitVARMxIDControl(seed = 42, ncores = 1)
)
Parameters(fit)
#>   parameter    block to from
#> 1   mu[1,1] setpoint y1 <NA>
#> 2   mu[2,1] setpoint y2 <NA>
#> 3 beta[1,1]  effects y1   y1
#> 4 beta[2,1]  effects y2   y1
#> 5 beta[1,2]  effects y1   y2
#> 6 beta[2,2]  effects y2   y2
#> 7  psi[1,1]    noise y1   y1
#> 8  psi[2,1]    noise y2   y1
#> 9  psi[2,2]    noise y2   y2
# }
```
