# Refit Some IDs of a Fitted Model

Fits the given ids again with other fitting options (starting values,
tries, seed, rescue ladder) and puts the new fits in place of the old
ones. The model of each `id` is the model of `object`: only the fitting
options can change.

## Usage

``` r
Refit(object, id = NULL, start = NULL, control = FitVARMxIDControl())
```

## Arguments

- object:

  Object of class `varmxid` from
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
  or
  [`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md)
  with `method = "ml"`.

- id:

  Vector of ids to refit. The default is every id that did not converge.

- start:

  Character string. Starting values, as in
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).
  `NULL` (the default) keeps the choice of `object`.

- control:

  Fitting options from
  [`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md),
  for example more tries or another `seed`. Each `id` keeps the units it
  was fitted in: `scale` in `control` is not used.

## Value

`object` with the new fits of `id` in `model`, `output`, `converged`,
`fitting`, and `diagnostics` (and, for a fit with `se = "small"` or
`bias_correct = TRUE`, in `small` and `bias`). A refit replaces the old
fit whether or not it converges. The rescue from the estimates of other
ids (`rescue` in
[`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md))
uses the refitted ids only.

## See also

Other VAR Functions:
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md),
[`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md),
[`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md),
[`LDL()`](https://jeksterslab.github.io/fitVARMxID/reference/LDL.md),
[`Parameters()`](https://jeksterslab.github.io/fitVARMxID/reference/Parameters.md),
[`Softplus()`](https://jeksterslab.github.io/fitVARMxID/reference/Softplus.md)

## Author

Ivan Jacob Agaloos Pesigan

## Examples

``` r
# \donttest{
set.seed(42)
k <- 2
sim <- simStateSpace::SimSSMVARFixed(
  n = 3,
  time = 50,
  mu0 = rep(x = 0, times = k),
  sigma0_l = diag(k),
  alpha = rep(x = 0, times = k),
  beta = 0.5 * diag(k),
  psi_l = 0.3 * diag(k)
)
data <- as.data.frame(sim)
fit <- FitVARMxID(
  data = data,
  observed = c("y1", "y2"),
  id = "id",
  control = FitVARMxIDControl(seed = 42, ncores = 1)
)
fit <- Refit(
  object = fit,
  id = 1,
  control = FitVARMxIDControl(seed = 1, tries_local = 50, ncores = 1)
)
converged(fit)
#>    1    2    3 
#> TRUE TRUE TRUE 
# }
```
