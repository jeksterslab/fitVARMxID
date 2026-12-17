# Fit the First-Order Vector Autoregressive Model by ID

The function fits the first-order vector autoregressive model for each
unit ID.

## Usage

``` r
FitVARMxID(
  data,
  observed,
  id,
  time = NULL,
  ct = FALSE,
  center = TRUE,
  noise = c("full", "diag"),
  error = c("none", "diag", "full"),
  initial = c("stationary", "diffuse", "values", "free"),
  free = list(),
  values = list(),
  lbound = list(),
  ubound = list(),
  equal = list(),
  stable = FALSE,
  method = c("ml", "ols"),
  start = c("data", "default"),
  se = c("model", "small"),
  bias_correct = FALSE,
  control = FitVARMxIDControl(),
  ...
)
```

## Arguments

- data:

  Data frame. A data frame object of data for potentially multiple
  subjects that contain a column of subject ID numbers (i.e., an ID
  variable), and at least one column of observed values.

- observed:

  Character vector. A vector of character strings of the names of the
  observed variables in the data.

- id:

  Character string. A character string of the name of the ID variable in
  the data.

- time:

  Character string. A character string of the name of the TIME variable
  in the data. Used when `ct = TRUE`.

- ct:

  Logical. If TRUE, fit a continuous-time vector autoregressive model.
  If FALSE, fit a discrete-time vector autoregressive model.

- center:

  Logical. If `TRUE`, use the mean-centered (mean-reverting) state
  equation. When `center = TRUE`, `intercept` is implied and the
  `setpoint` is estimated. When `center = FALSE`, `intercept` is
  estimated and `setpoint` is implied.

- noise:

  Character string. Structure of the `noise` block
  (\\(\boldsymbol{\Psi}\\): the process noise covariance matrix in DT,
  the diffusion matrix in CT): `"full"` (the default), a symmetric
  matrix, or `"diag"`, a diagonal matrix.

- error:

  Character string. Structure of the `error` block
  (\\(\boldsymbol{\Theta}\\): the measurement error covariance matrix):
  `"none"` (the default), fixed at zero (no measurement error),
  `"diag"`, a diagonal matrix, or `"full"`, a symmetric matrix. With
  `"diag"` or `"full"`, `error` is estimated.

- initial:

  Character string. The initial condition (`init_mean`,
  \\(\boldsymbol{\mu}\_{0}\\), and `init_cov`,
  \\(\boldsymbol{\Sigma}\_{0}\\)). `"stationary"` (the default): the
  mean and the covariance matrix implied by the stationary process.
  `"diffuse"`: a zero mean and an identity covariance matrix, not
  implied by the process (estimates outside the stationary region are
  then possible). `"values"`: fixed at `values$init_mean` (zero if
  `NULL`) and `values$init_cov`. `"free"`: estimated (weakly identified
  with a single series; starting values from `values`).

- free:

  Named list by block. Which elements of each block are estimated. The
  blocks are `setpoint` (\\(\boldsymbol{\mu}\\), with `center = TRUE`),
  `intercept` (\\(\boldsymbol{\alpha}\\), with `center = FALSE`),
  `effects` (\\(\boldsymbol{\beta}\\): the autoregressive and
  cross-lagged effects in DT, the drift matrix in CT), `noise`
  (\\(\boldsymbol{\Psi}\\)), `obs_intercept` (\\(\boldsymbol{\nu}\\)),
  `error` (\\(\boldsymbol{\Theta}\\)), `init_mean`
  (\\(\boldsymbol{\mu}\_{0}\\)), and `init_cov`
  (\\(\boldsymbol{\Sigma}\_{0}\\)); see the notation table in Details.
  Each element is `TRUE` or `FALSE` for the whole block, or a logical
  vector or matrix of the block's shape. `FALSE` fixes the block (or the
  element) at `values`. A block left out keeps its default: `setpoint`,
  `intercept`, `effects`, and `noise` are estimated, `obs_intercept` is
  fixed at zero, and `error`, `init_mean`, and `init_cov` follow `error`
  and `initial`. For the covariance blocks (`noise`, `error`,
  `init_cov`), `free` is a symmetric logical matrix: the diagonal frees
  the variances and the lower triangle the elements of the LDL factor.
  All free, diagonal, and all fixed are exact. A fixed off-diagonal
  element fixes the element of the LDL factor (at its value in
  `values`), not the covariance, unless the earlier variables are
  uncorrelated.

- values:

  Named list by block. Starting values of the free elements and values
  of the fixed elements. Mean blocks are vectors and `effects` is a
  matrix. Covariance blocks are covariance matrices (symmetric and
  positive definite). Each element can also be a list with one value per
  `id`. A block left out starts from the data (`start = "data"`) or from
  the defaults: zero for the mean blocks, a diagonal `effects` matrix
  with 0.001 (DT) or -0.001 (CT), and identity covariance matrices
  (`softplus(1)` on the diagonal).

- lbound, ubound:

  Named lists by block. Lower and upper bounds of the free elements. For
  `effects`, the defaults are `-2.5` and `2.5` in DT; in CT, no lower
  bound and an upper bound of `-1e-05` on the diagonal. For the
  covariance blocks, the bounds apply to the variances only (a vector,
  or a matrix with `NA` off the diagonal); they must be positive.

- equal:

  Named list by block. `equal$noise = TRUE` (or `error`, `init_cov`)
  constrains the free variances of the block to be equal, estimated as a
  single shared parameter.

- stable:

  Logical. If `TRUE`, every trial value of `effects` is stable (in
  discrete time, the eigenvalues of the transition matrix are inside the
  unit circle; in continuous time, the eigenvalues of the drift matrix
  have negative real parts), so the estimates are stable too. `effects`
  is then a function of other parameters: with every element free, the
  reparameterization of Ansley and Kohn (discrete time) or the Lyapunov
  form \\((-\boldsymbol{\Psi} / 2 + \boldsymbol{M})
  \boldsymbol{V}^{-1}\\), with \\(\boldsymbol{V}\\) positive definite
  and \\(\boldsymbol{M}\\) skew-symmetric (continuous time); with a
  diagonal or triangular pattern in `free$effects`, the diagonal through
  \\(\tanh\\) (discrete time) or \\(-\mathrm{softplus}\\) (continuous
  time). Other patterns, `lbound$effects`, `ubound$effects`, and
  `method = "ols"` are errors.
  [`coef()`](https://rdrr.io/r/stats/coef.html) and
  [`vcov()`](https://rdrr.io/r/stats/vcov.html) report `effects` as
  usual (standard errors by the delta method). With
  `initial = "stationary"` (the default), the estimates are already
  stable in practice: the stationary initial covariance keeps the
  likelihood inside the stable region. `stable = TRUE` matters with the
  other `initial` options. Default: `FALSE`.

- method:

  Character string. If `"ml"` (the default), fit the state space model
  by maximum likelihood with the Kalman filter in OpenMx. If `"ols"`,
  estimate the discrete-time model without measurement error in closed
  form: the least squares regression of \\(\boldsymbol{y}\_{t}\\) on
  \\(\boldsymbol{y}\_{t - 1}\\) (iterated feasible generalized least
  squares when elements of `effects` are fixed), which is maximum
  likelihood conditional on the first observation. Only pairs of rows
  \\(t\\) and \\(t - 1\\) complete on every observed variable are used;
  with missing data, `method = "ml"`, which uses partially observed
  rows, is recommended. `method = "ols"` supports `ct = FALSE`,
  `error = "none"`, a fixed `obs_intercept`, `setpoint` or `intercept`
  free or fixed as a whole, free or fixed elements of `effects`, and a
  free `noise` (full or diagonal); other options stop with an error. The
  sampling covariance matrix is the inverse of the conditional
  information matrix (the delta method for `setpoint`); with
  `se = "small"`, the small-sample (HC3-type) sandwich. An `id` is
  reported as not converged when it has fewer than \\(k + 2\\) pairs of
  complete rows. An `effects` estimate that is not stable is reported
  with a warning. The -2 log-likelihood (`-2LL`) is conditional and not
  comparable with that of `method = "ml"`.
  [`coef()`](https://rdrr.io/r/stats/coef.html),
  [`vcov()`](https://rdrr.io/r/stats/vcov.html),
  [`confint()`](https://rdrr.io/r/stats/confint.html),
  [`summary()`](https://rdrr.io/r/base/summary.html), and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) work as with
  `method = "ml"`.

- start:

  Character string. Starting values of the free parameters of the blocks
  not given in `values`. If `"data"` (the default), each `id` starts
  from estimates computed from its own data: the least squares
  regression of \\(\boldsymbol{y}\_{t}\\) on \\(\boldsymbol{y}\_{t -
  1}\\) over pairs of complete rows for `effects`, `intercept`, and
  `noise`, the person means for `setpoint`, corrected Yule-Walker
  estimates when `error` is estimated, and, when `ct = TRUE`, the drift
  matrix and diffusion matrix implied by these estimates and the mean
  time interval. Starting values are projected to the stable region and
  kept inside the bounds. An `id` with fewer than \\(k + 2\\) pairs of
  complete rows, where \\(k\\) is the number of observed variables, uses
  the default starting values. The fit starts with
  [`OpenMx::mxRun()`](https://rdrr.io/pkg/OpenMx/man/mxRun.html),
  followed, only if needed, by a short
  [`OpenMx::mxTryHard()`](https://rdrr.io/pkg/OpenMx/man/mxTryHard.html)
  and the rescue passes (see
  [`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)).
  A fit that ends at a boundary solution skips the rescue passes: a
  parameter sits at a bound that is not an allowed one and that the
  rescue passes cannot widen, its gradient points out of the admissible
  region, and the gradient of every other parameter is below `1e-2`.
  With `ct = TRUE`, this is typically a drift diagonal at its upper
  bound (`-1e-10`): the data look non-stationary. Such an `id` is
  reported as not converged (`fitting$boundary` is `TRUE`); its
  estimates are the constrained maximum, and its standard errors are not
  valid. If `"default"`, every `id` starts from the same default values
  (see `values`) and the fit starts with
  [`OpenMx::mxTryHard()`](https://rdrr.io/pkg/OpenMx/man/mxTryHard.html),
  as in fitVARMxID 1.0.6 and earlier. Values given in `values` are never
  replaced.

- se:

  Character string. The sampling covariance matrix the methods use by
  default. `"model"` (the default): the inverse of the information
  matrix. `"small"`: for discrete-time models without measurement error,
  with `effects` and the `setpoint` (or `intercept`) free, the
  small-sample (HC3-type) sandwich of the `intercept`/`setpoint` and
  `effects` blocks from the least squares regression of
  \\(\boldsymbol{y}\_{t}\\) on \\(\boldsymbol{y}\_{t - 1}\\) (the delta
  method for the `setpoint`); the other blocks use `"model"`. In a
  simulation (2026; \\(k\\) = 2 and 3, \\(T\\) from 20 to 150), the
  model-based standard errors of `effects` were too small for short
  series (about .81 to .88 of the empirical standard deviation at \\(T =
  20\\)), and the HC3-type ones were close (.98 to 1.08; Wald coverage
  .91 to .95).

- bias_correct:

  Logical. If `TRUE`, [`coef()`](https://rdrr.io/r/stats/coef.html)
  returns `effects` corrected for the small-sample bias of the least
  squares estimate (Nicholls and Pope, 1988; Pope, 1990), evaluated at
  the least squares estimate. For the same models as `se = "small"`,
  which pairs with it. The correction is `NA` for an `id` whose
  estimate, or corrected estimate, is not stable
  (`converged(fit, details = TRUE)$bias_corrected`). In the simulation
  above, the correction removed 50 to 100 percent of the bias at little
  cost in variance. Default: `FALSE`.

- control:

  List. Fitting options from
  [`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)
  (`seed`, `tries_explore`, `tries_local`, `max_attempts`, `rescue`,
  `silent`, `ncores`).

- ...:

  Not used: any argument here is an error. For an argument of fitVARMxID
  1.0 (`beta_free`, `psi_diag`, `psi_d_values`, `robust`, `seed`, ...),
  removed in 1.1.1, the error names its replacement.

## Value

Returns an object of class `varmxid` which is a list with the following
elements:

- call:

  Function call.

- args:

  List of function arguments.

- fun:

  Function used ("FitVARMxID").

- model:

  A list of generated OpenMx models.

- output:

  A list of fitted OpenMx models (`method = "ml"`), or a list per `id`
  with the estimates (`coef`), the sampling covariance matrices (`vcov`,
  `vcov_robust`), the conditional -2 log-likelihood (`m2ll`), the number
  of pairs of complete rows (`n`), and whether `effects` is stable
  (`stable`) (`method = "ols"`).

- converged:

  A logical vector indicating converged cases.

- se:

  The `se` of the fit, the default of the methods.

- fitting:

  A data frame with one row per `id`: `step`, the fitting pass that
  ended the fit (`"run"`, `"tryhard"`, `"rescue1"`, `"rescue2"`,
  `"peer"`, or `"optimizer"`; see `start` and
  [`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md);
  `"ols"` for `method = "ols"`; `"skipped"` for an `id` that was not
  fitted), `criterion`, the test that accepted the fit (`"gradient"`:
  the largest absolute gradient is below `1e-2`; `"newton"`: the
  improvement in `-2LL` that a Newton step would still make is below
  `1e-4`; `NA` if the fit did not converge or for `method = "ols"`),
  `boundary`, `TRUE` if the fit did not converge because it ended at a
  boundary solution (see `start`), and `seconds`, the time spent fitting
  the `id`.

- diagnostics:

  A data frame with one row per `id` (see
  [`converged()`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)
  with `details = TRUE`): the data, the fit, the estimates, and, for an
  `id` that did not converge, the `reason` (`"data"`, `"error"`,
  `"status"`, `"hessian"`, `"bounds"`, or `"gradient"`) and a `message`.

## Details

### Measurement Model

By default, the measurement model is given by \$\$ \boldsymbol{y}\_{i,
t} = \boldsymbol{\eta}\_{i, t} . \$\$ However, the full measurement
model can be parameterized as follows \$\$ \boldsymbol{y}\_{i, t} =
\boldsymbol{\nu}\_{i} + \boldsymbol{\Lambda} \boldsymbol{\eta}\_{i, t} +
\boldsymbol{\varepsilon}\_{i, t}, \quad \mathrm{with} \quad
\boldsymbol{\varepsilon}\_{i, t} \sim \mathcal{N} \left( \boldsymbol{0},
\boldsymbol{\Theta}\_{i} \right) \$\$ where \\(\boldsymbol{y}\_{i,
t}\\), \\(\boldsymbol{\eta}\_{i, t}\\), and
\\(\boldsymbol{\varepsilon}\_{i, t}\\) are random variables and
\\(\boldsymbol{\nu}\_{i}\\), \\(\boldsymbol{\Lambda}\\), and
\\(\boldsymbol{\Theta}\_{i}\\) are model parameters.
\\(\boldsymbol{y}\_{i, t}\\) represents a vector of observed random
variables, \\(\boldsymbol{\eta}\_{i, t}\\) a vector of latent random
variables, and \\(\boldsymbol{\varepsilon}\_{i, t}\\) a vector of random
measurement errors, at time \\(t\\) and individual \\(i\\).
\\(\boldsymbol{\nu}\_{i}\\), denotes a vector of intercepts (fixed to a
null vector by default), \\(\boldsymbol{\Lambda}\\) a matrix of factor
loadings, and \\(\boldsymbol{\Theta}\_{i}\\) the covariance matrix of
\\(\boldsymbol{\varepsilon}\\). In this model,
\\(\boldsymbol{\Lambda}\\) is an identity matrix and
\\(\boldsymbol{\Theta}\_{i}\\) is a diagonal matrix.

### Discrete-Time Dynamic Structure

The dynamic structure is given by \$\$ \boldsymbol{\eta}\_{i, t} =
\boldsymbol{\alpha}\_{i} + \boldsymbol{\beta}\_{i}
\boldsymbol{\eta}\_{i, t - 1} + \boldsymbol{\zeta}\_{i, t}, \quad
\mathrm{with} \quad \boldsymbol{\zeta}\_{i, t} \sim \mathcal{N} \left(
\boldsymbol{0}, \boldsymbol{\Psi}\_{i} \right) \$\$ where
\\(\boldsymbol{\eta}\_{i, t}\\), \\(\boldsymbol{\eta}\_{i, t - 1}\\),
and \\(\boldsymbol{\zeta}\_{i, t}\\) are random variables, and
\\(\boldsymbol{\alpha}\_{i}\\), \\(\boldsymbol{\beta}\_{i}\\), and
\\(\boldsymbol{\Psi}\_{i}\\) are model parameters. Here,
\\(\boldsymbol{\eta}\_{i, t}\\) is a vector of latent variables at time
\\(t\\) and individual \\(i\\), \\(\boldsymbol{\eta}\_{i, t - 1}\\)
represents a vector of latent variables at time \\(t - 1\\) and
individual \\(i\\), and \\(\boldsymbol{\zeta}\_{i, t}\\) represents a
vector of dynamic noise at time \\(t\\) and individual \\(i\\).
\\(\boldsymbol{\alpha}\_{i}\\) denotes a vector of intercepts,
\\(\boldsymbol{\beta}\_{i}\\) a matrix of autoregression and cross
regression coefficients, and \\(\boldsymbol{\Psi}\_{i}\\) the covariance
matrix of \\(\boldsymbol{\zeta}\_{i, t}\\).

If `center = TRUE`, the dynamic structure is parameterized as follows
\$\$ \boldsymbol{\eta}\_{i, t} = \boldsymbol{\mu}\_{i} +
\boldsymbol{\beta}\_{i} \left( \boldsymbol{\eta}\_{i, t - 1} -
\boldsymbol{\mu}\_{i} \right) + \boldsymbol{\zeta}\_{i, t} \$\$ where
\\(\boldsymbol{\mu}\_{i}\\) is equilibrium level of the latent state
toward which the system is pulled over time.

### Continuous-Time Dynamic Structure

The continuous-time parameterization, when `ct = TRUE`, for the dynamic
structure is given by \$\$ \mathrm{d} \boldsymbol{\eta}\_{i, t} = \left(
\boldsymbol{\alpha}\_{i} + \boldsymbol{\beta}\_{i}
\boldsymbol{\eta}\_{i, t} \right) \mathrm{d} t +
\boldsymbol{\Psi}\_{i}^{\frac{1}{2}} \mathrm{d} \boldsymbol{W}\_{i, t}
\$\$ note that \\(\mathrm{d}\boldsymbol{W}\\) is a Wiener process or
Brownian motion, which represents random fluctuations.

If `center = TRUE`, the dynamic structure is parameterized as follows
\$\$ \mathrm{d} \boldsymbol{\eta}\_{i, t} = \boldsymbol{\beta}\_{i}
\left( \boldsymbol{\eta}\_{i, t} - \boldsymbol{\mu}\_{i} \right)
\mathrm{d} t + \boldsymbol{\Psi}\_{i}^{\frac{1}{2}} \mathrm{d}
\boldsymbol{W}\_{i, t} \$\$

## Convergence and failed ids

An `id` has converged when the optimizer status is 0, the gradient (or
the Newton step) meets its criterion, the Hessian is positive definite
(so that the sampling covariance matrix exists), and no estimate sits at
a bound that is not allowed (a variance at its lower bound is allowed).
The model of an `id` is never changed to make it converge: only the
fitting effort (starting values, tries, optimizer) is.

Before fitting, an `id` is skipped (`reason = "data"`) when it has fewer
than \\(k + 2\\) time points complete on every observed variable, an
observed variable that is constant or all missing, or, with `ct = TRUE`,
a missing, duplicated, or decreasing `time`. An error while building or
fitting one `id` marks that `id` (`reason = "error"`); the other ids are
fitted. One warning at the end of the call gives the number of ids that
did not converge, by reason, and one the number of converged ids with a
variance at its lower bound (about zero; its standard error is not
usable, and a Wald test of a zero variance is not valid).

`var_near_zero` in
[`converged()`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)
with `details = TRUE` names the variances of `noise` and `error`
estimated at or below `1e-4`, in the units of the data. If such a
variance is in fact zero, the standard errors of that `id`, also those
of `effects` and of the other variances, are too small, since they treat
the variance as known: in a simulation (2026), the coverage of the 95
percent Wald intervals was .33 to .61 for these ids and .94 to .97 for
the others. Such an `id` still counts as converged. If the variables
have a small scale (variances near `1e-4`), rescale them first.

By default, the methods return the converged ids only (`all = TRUE`
returns every `id`, with `NA` for the others). Dropping the ids that did
not converge is not ignorable: they tend to be short series, series near
a unit root, and series with variances near zero. Report the proportion
of ids that converged and the reasons
([`converged()`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)
with `details = TRUE`), and try
[`Refit()`](https://jeksterslab.github.io/fitVARMxID/reference/Refit.md)
with more tries or another `seed` before dropping an `id`.

## References

Hunter, M. D. (2017). State space modeling in an open source, modular,
structural equation modeling environment. *Structural Equation Modeling:
A Multidisciplinary Journal*, *25*(2), 307-324.
[doi:10.1080/10705511.2017.1369354](https://doi.org/10.1080/10705511.2017.1369354)

Neale, M. C., Hunter, M. D., Pritikin, J. N., Zahery, M., Brick, T. R.,
Kirkpatrick, R. M., Estabrook, R., Bates, T. C., Maes, H. H., & Boker,
S. M. (2015). OpenMx 2.0: Extended structural equation and statistical
modeling. *Psychometrika*, *81*(2), 535-549.
[doi:10.1007/s11336-014-9435-8](https://doi.org/10.1007/s11336-014-9435-8)

## See also

Other VAR Functions:
[`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md),
[`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md),
[`LDL()`](https://jeksterslab.github.io/fitVARMxID/reference/LDL.md),
[`Parameters()`](https://jeksterslab.github.io/fitVARMxID/reference/Parameters.md),
[`Refit()`](https://jeksterslab.github.io/fitVARMxID/reference/Refit.md),
[`Softplus()`](https://jeksterslab.github.io/fitVARMxID/reference/Softplus.md)

## Author

Ivan Jacob Agaloos Pesigan

## Examples

``` r
# \donttest{
# Generate data using the simStateSpace package-------------------------
library(simStateSpace)
set.seed(42)
n <- 5
time <- 100
p <- 2
alpha <- rep(x = 0, times = p)
beta <- 0.50 * diag(p)
psi <- 0.001 * diag(p)
psi_l <- t(chol(psi))
mu0 <- SSMMeanEta(
  beta = beta,
  alpha = alpha
)
sigma0 <- SSMCovEta(
  beta = beta,
  psi = psi
)
sigma0_l <- t(chol(sigma0))
sim <- SimSSMVARFixed(
  n = n,
  time = time,
  mu0 = mu0,
  sigma0_l = sigma0_l,
  alpha = alpha,
  beta = beta,
  psi_l = psi_l
)
data <- as.data.frame(sim)

# Fit the model---------------------------------------------------------
# center = TRUE
library(fitVARMxID)
fit <- FitVARMxID(
  data = data,
  observed = paste0("y", seq_len(p)),
  id = "id",
  center = TRUE
)
print(fit)
#> Call:
#> FitVARMxID(data = data, observed = paste0("y", seq_len(p)), id = "id", 
#>     center = TRUE)
#> 
#> Convergence:
#> 100.0%
#> 
#> Estimated parameters per individual.
#>  id    block parameter to from     est
#>   1 setpoint   mu[1,1] y1 <NA>  0.0058
#>   1 setpoint   mu[2,1] y2 <NA>  0.0071
#>   1  effects beta[1,1] y1   y1  0.3316
#>   1  effects beta[2,1] y2   y1 -0.0198
#>   1  effects beta[1,2] y1   y2  0.0270
#>   1  effects beta[2,2] y2   y2  0.5393
#>   1    noise  psi[1,1] y1   y1  0.0010
#>   1    noise  psi[2,1] y2   y1  0.0001
#>   1    noise  psi[2,2] y2   y2  0.0009
#>   2 setpoint   mu[1,1] y1 <NA> -0.0028
#>   2 setpoint   mu[2,1] y2 <NA> -0.0199
#>   2  effects beta[1,1] y1   y1  0.5467
#>   2  effects beta[2,1] y2   y1 -0.0201
#>   2  effects beta[1,2] y1   y2 -0.0488
#>   2  effects beta[2,2] y2   y2  0.2975
#>   2    noise  psi[1,1] y1   y1  0.0008
#>   2    noise  psi[2,1] y2   y1  0.0001
#>   2    noise  psi[2,2] y2   y2  0.0011
#>   3 setpoint   mu[1,1] y1 <NA> -0.0043
#>   3 setpoint   mu[2,1] y2 <NA> -0.0017
#>   3  effects beta[1,1] y1   y1  0.5281
#>   3  effects beta[2,1] y2   y1 -0.3325
#>   3  effects beta[1,2] y1   y2  0.0109
#>   3  effects beta[2,2] y2   y2  0.3614
#>   3    noise  psi[1,1] y1   y1  0.0009
#>   3    noise  psi[2,1] y2   y1 -0.0002
#>   3    noise  psi[2,2] y2   y2  0.0012
#>   4 setpoint   mu[1,1] y1 <NA> -0.0131
#>   4 setpoint   mu[2,1] y2 <NA>  0.0033
#>   4  effects beta[1,1] y1   y1  0.1608
#>   4  effects beta[2,1] y2   y1 -0.1218
#>   4  effects beta[1,2] y1   y2 -0.0299
#>   4  effects beta[2,2] y2   y2  0.4818
#>   4    noise  psi[1,1] y1   y1  0.0007
#>   4    noise  psi[2,1] y2   y1  0.0000
#>   4    noise  psi[2,2] y2   y2  0.0010
#>   5 setpoint   mu[1,1] y1 <NA> -0.0011
#>   5 setpoint   mu[2,1] y2 <NA>  0.0033
#>   5  effects beta[1,1] y1   y1  0.2991
#>   5  effects beta[2,1] y2   y1  0.0349
#>   5  effects beta[1,2] y1   y2 -0.0802
#>   5  effects beta[2,2] y2   y2  0.4659
#>   5    noise  psi[1,1] y1   y1  0.0010
#>   5    noise  psi[2,1] y2   y1 -0.0002
#>   5    noise  psi[2,2] y2   y2  0.0009
summary(fit)
#> Call:
#> FitVARMxID(data = data, observed = paste0("y", seq_len(p)), id = "id", 
#>     center = TRUE)
#> 
#> Convergence:
#> 100.0%
#> 
#> Estimated parameters per individual.
#>  id    block parameter to from     est
#>   1 setpoint   mu[1,1] y1 <NA>  0.0058
#>   1 setpoint   mu[2,1] y2 <NA>  0.0071
#>   1  effects beta[1,1] y1   y1  0.3316
#>   1  effects beta[2,1] y2   y1 -0.0198
#>   1  effects beta[1,2] y1   y2  0.0270
#>   1  effects beta[2,2] y2   y2  0.5393
#>   1    noise  psi[1,1] y1   y1  0.0010
#>   1    noise  psi[2,1] y2   y1  0.0001
#>   1    noise  psi[2,2] y2   y2  0.0009
#>   2 setpoint   mu[1,1] y1 <NA> -0.0028
#>   2 setpoint   mu[2,1] y2 <NA> -0.0199
#>   2  effects beta[1,1] y1   y1  0.5467
#>   2  effects beta[2,1] y2   y1 -0.0201
#>   2  effects beta[1,2] y1   y2 -0.0488
#>   2  effects beta[2,2] y2   y2  0.2975
#>   2    noise  psi[1,1] y1   y1  0.0008
#>   2    noise  psi[2,1] y2   y1  0.0001
#>   2    noise  psi[2,2] y2   y2  0.0011
#>   3 setpoint   mu[1,1] y1 <NA> -0.0043
#>   3 setpoint   mu[2,1] y2 <NA> -0.0017
#>   3  effects beta[1,1] y1   y1  0.5281
#>   3  effects beta[2,1] y2   y1 -0.3325
#>   3  effects beta[1,2] y1   y2  0.0109
#>   3  effects beta[2,2] y2   y2  0.3614
#>   3    noise  psi[1,1] y1   y1  0.0009
#>   3    noise  psi[2,1] y2   y1 -0.0002
#>   3    noise  psi[2,2] y2   y2  0.0012
#>   4 setpoint   mu[1,1] y1 <NA> -0.0131
#>   4 setpoint   mu[2,1] y2 <NA>  0.0033
#>   4  effects beta[1,1] y1   y1  0.1608
#>   4  effects beta[2,1] y2   y1 -0.1218
#>   4  effects beta[1,2] y1   y2 -0.0299
#>   4  effects beta[2,2] y2   y2  0.4818
#>   4    noise  psi[1,1] y1   y1  0.0007
#>   4    noise  psi[2,1] y2   y1  0.0000
#>   4    noise  psi[2,2] y2   y2  0.0010
#>   5 setpoint   mu[1,1] y1 <NA> -0.0011
#>   5 setpoint   mu[2,1] y2 <NA>  0.0033
#>   5  effects beta[1,1] y1   y1  0.2991
#>   5  effects beta[2,1] y2   y1  0.0349
#>   5  effects beta[1,2] y1   y2 -0.0802
#>   5  effects beta[2,2] y2   y2  0.4659
#>   5    noise  psi[1,1] y1   y1  0.0010
#>   5    noise  psi[2,1] y2   y1 -0.0002
#>   5    noise  psi[2,2] y2   y2  0.0009
coef(fit)
#> $`1`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#>  5.794708e-03  7.106203e-03  3.316128e-01 -1.976311e-02  2.701811e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  5.392600e-01  9.953216e-04  6.207966e-05  9.262859e-04 
#> 
#> $`2`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0028415738 -0.0199122172  0.5466784932 -0.0201029613 -0.0487578580 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.2974501640  0.0007904391  0.0001392242  0.0010550294 
#> 
#> $`3`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0042622834 -0.0017317444  0.5281054349 -0.3325010443  0.0108537121 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.3614197704  0.0009432482 -0.0002017399  0.0011560434 
#> 
#> $`4`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -1.309553e-02  3.261013e-03  1.608442e-01 -1.218245e-01 -2.989187e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  4.818154e-01  7.231707e-04  4.352508e-06  1.007466e-03 
#> 
#> $`5`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0011103680  0.0033150458  0.2990589770  0.0348644289 -0.0801678508 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.4658907351  0.0009954764 -0.0001656674  0.0008606443 
#> 
vcov(fit)
#> $`1`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    2.224532e-05  2.743978e-06 -5.546254e-06  5.372262e-06  1.426044e-05
#> mu[2,1]    2.743978e-06  4.246264e-05 -8.597228e-08  2.688377e-07 -6.085782e-06
#> beta[1,1] -5.546254e-06 -8.597228e-08  8.856829e-03  5.016226e-04 -6.328810e-04
#> beta[2,1]  5.372262e-06  2.688377e-07  5.016226e-04  8.222976e-03 -5.460701e-05
#> beta[1,2]  1.426044e-05 -6.085782e-06 -6.328810e-04 -5.460701e-05  7.838473e-03
#> beta[2,2]  1.561418e-06  2.505689e-05 -3.585433e-05 -5.711767e-04  4.374939e-04
#> psi[1,1]  -6.352840e-11  4.506895e-10 -6.470746e-08 -2.599337e-09 -2.269064e-09
#> psi[2,1]   1.052111e-09  1.585311e-09 -1.344950e-08 -4.601780e-08 -4.237818e-08
#> psi[2,2]   2.045105e-10 -5.690354e-10 -2.213622e-09  1.290046e-09 -6.457614e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]    1.561418e-06 -6.352840e-11  1.052111e-09  2.045105e-10
#> mu[2,1]    2.505689e-05  4.506895e-10  1.585311e-09 -5.690354e-10
#> beta[1,1] -3.585433e-05 -6.470746e-08 -1.344950e-08 -2.213622e-09
#> beta[2,1] -5.711767e-04 -2.599337e-09 -4.601780e-08  1.290046e-09
#> beta[1,2]  4.374939e-04 -2.269064e-09 -4.237818e-08 -6.457614e-09
#> beta[2,2]  7.234890e-03  3.311904e-09  1.103712e-08 -1.024723e-07
#> psi[1,1]   3.311904e-09  1.981857e-08  1.237245e-09  7.716143e-11
#> psi[2,1]   1.103712e-08  1.237245e-09  9.257246e-09  1.150914e-09
#> psi[2,2]  -1.024723e-07  7.716143e-11  1.150914e-09  1.716566e-08
#> 
#> $`2`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    3.711419e-05  1.027997e-06 -1.261097e-06 -1.486564e-06 -6.233832e-06
#> mu[2,1]    1.027997e-06  2.111878e-05 -5.441472e-07 -5.153028e-06  3.401094e-06
#> beta[1,1] -1.261097e-06 -5.441472e-07  7.020160e-03  1.240256e-03 -7.462438e-04
#> beta[2,1] -1.486564e-06 -5.153028e-06  1.240256e-03  9.418386e-03 -1.528442e-04
#> beta[1,2] -6.233832e-06  3.401094e-06 -7.462438e-04 -1.528442e-04  6.909722e-03
#> beta[2,2] -5.121766e-07 -6.252372e-06 -1.318085e-04 -9.992959e-04  1.212499e-03
#> psi[1,1]   1.730593e-10  4.489126e-10 -8.318409e-08 -4.759713e-09 -5.442085e-10
#> psi[2,1]   4.312882e-10  1.152270e-09 -1.542645e-09 -3.006160e-08 -4.177018e-08
#> psi[2,2]  -6.283064e-11 -1.487382e-10 -2.309346e-10 -5.640727e-10 -4.990877e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -5.121766e-07  1.730593e-10  4.312882e-10 -6.283064e-11
#> mu[2,1]   -6.252372e-06  4.489126e-10  1.152270e-09 -1.487382e-10
#> beta[1,1] -1.318085e-04 -8.318409e-08 -1.542645e-09 -2.309346e-10
#> beta[2,1] -9.992959e-04 -4.759713e-09 -3.006160e-08 -5.640727e-10
#> beta[1,2]  1.212499e-03 -5.442085e-10 -4.177018e-08 -4.990877e-09
#> beta[2,2]  9.204675e-03 -6.676209e-10 -4.393126e-09 -6.171610e-08
#> psi[1,1]  -6.676209e-10  1.249911e-08  2.199561e-09  3.881019e-10
#> psi[2,1]  -4.393126e-09  2.199561e-09  8.528494e-09  2.938913e-09
#> psi[2,2]  -6.171610e-08  3.881019e-10  2.938913e-09  2.226707e-08
#> 
#> $`3`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    4.014791e-05 -2.654771e-05 -4.975625e-06  3.475468e-08  6.951733e-06
#> mu[2,1]   -2.654771e-05  4.483616e-05 -7.484598e-06  1.159744e-05 -2.039440e-05
#> beta[1,1] -4.975625e-06 -7.484598e-06  8.624543e-03 -1.818945e-03  2.783359e-03
#> beta[2,1]  3.475468e-08  1.159744e-05 -1.818945e-03  1.025304e-02 -5.998133e-04
#> beta[1,2]  6.951733e-06 -2.039440e-05  2.783359e-03 -5.998133e-04  6.799069e-03
#> beta[2,2] -1.949051e-06  7.272733e-06 -6.214275e-04  3.312017e-03 -1.494257e-03
#> psi[1,1]  -1.435934e-09  1.121643e-09 -8.826189e-08  6.929778e-08 -1.226499e-08
#> psi[2,1]  -5.396723e-09 -2.352541e-09  1.363729e-07 -6.765505e-08  2.840567e-08
#> psi[2,2]   4.202743e-09 -3.177502e-10 -8.094416e-08  6.963136e-09 -5.265893e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -1.949051e-06 -1.435934e-09 -5.396723e-09  4.202743e-09
#> mu[2,1]    7.272733e-06  1.121643e-09 -2.352541e-09 -3.177502e-10
#> beta[1,1] -6.214275e-04 -8.826189e-08  1.363729e-07 -8.094416e-08
#> beta[2,1]  3.312017e-03  6.929778e-08 -6.765505e-08  6.963136e-09
#> beta[1,2] -1.494257e-03 -1.226499e-08  2.840567e-08 -5.265893e-09
#> beta[2,2]  8.032976e-03  3.710323e-09  4.544990e-09 -7.607333e-08
#> psi[1,1]   3.710323e-09  1.776845e-08 -3.803107e-09  8.297791e-10
#> psi[2,1]   4.544990e-09 -3.803107e-09  1.136244e-08 -4.702798e-09
#> psi[2,2]  -7.607333e-08  8.297791e-10 -4.702798e-09  2.676431e-08
#> 
#> $`4`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    1.043713e-05 -3.604407e-06  4.814483e-06 -1.627806e-06 -1.950334e-07
#> mu[2,1]   -3.604407e-06  3.796606e-05  3.521745e-07 -3.004570e-06  7.858687e-06
#> beta[1,1]  4.814483e-06  3.521745e-07  9.865937e-03  3.418339e-05  2.406001e-04
#> beta[2,1] -1.627806e-06 -3.004570e-06  3.418339e-05  1.342143e-02 -2.775423e-05
#> beta[1,2] -1.950334e-07  7.858687e-06  2.406001e-04 -2.775423e-05  5.469967e-03
#> beta[2,2]  7.301106e-08 -1.813228e-06 -3.518385e-06  3.344289e-04  1.495984e-05
#> psi[1,1]   1.859203e-10  6.042866e-10 -1.927756e-08  1.714159e-08  1.079609e-08
#> psi[2,1]   1.407528e-10 -3.191363e-09  6.775178e-09 -4.763079e-08 -6.118025e-08
#> psi[2,2]  -2.788237e-10 -8.534545e-10 -6.773533e-09  3.717278e-10 -7.500276e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]    7.301106e-08  1.859203e-10  1.407528e-10 -2.788237e-10
#> mu[2,1]   -1.813228e-06  6.042866e-10 -3.191363e-09 -8.534545e-10
#> beta[1,1] -3.518385e-06 -1.927756e-08  6.775178e-09 -6.773533e-09
#> beta[2,1]  3.344289e-04  1.714159e-08 -4.763079e-08  3.717278e-10
#> beta[1,2]  1.495984e-05  1.079609e-08 -6.118025e-08 -7.500276e-09
#> beta[2,2]  7.419051e-03 -1.701849e-09  1.858643e-08 -9.163029e-08
#> psi[1,1]  -1.701849e-09  1.046049e-08  6.375945e-11  1.159748e-12
#> psi[2,1]   1.858643e-08  6.375945e-11  7.297128e-09  9.075192e-11
#> psi[2,2]  -9.163029e-08  1.159748e-12  9.075192e-11  2.030675e-08
#> 
#> $`5`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    2.115795e-05 -6.312471e-06 -9.190925e-07 -7.449637e-06  2.699165e-07
#> mu[2,1]   -6.312471e-06  2.876534e-05  3.527609e-08  9.705394e-08 -8.259431e-07
#> beta[1,1] -9.190925e-07  3.527609e-08  9.208967e-03 -1.527457e-03  1.910785e-03
#> beta[2,1] -7.449637e-06  9.705394e-08 -1.527457e-03  8.067526e-03 -3.231555e-04
#> beta[1,2]  2.699165e-07 -8.259431e-07  1.910785e-03 -3.231555e-04  9.374553e-03
#> beta[2,2] -5.868322e-08 -7.868712e-06 -3.160665e-04  1.665075e-03 -1.546101e-03
#> psi[1,1]  -1.656921e-10 -2.962799e-11 -6.108821e-08  1.076466e-08 -2.394127e-09
#> psi[2,1]  -1.084744e-09 -4.360799e-10  1.338459e-08 -2.490565e-08 -2.717002e-08
#> psi[2,2]   5.231743e-10  2.351077e-10 -6.498216e-10 -7.737617e-09  2.271935e-08
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -5.868322e-08 -1.656921e-10 -1.084744e-09  5.231743e-10
#> mu[2,1]   -7.868712e-06 -2.962799e-11 -4.360799e-10  2.351077e-10
#> beta[1,1] -3.160665e-04 -6.108821e-08  1.338459e-08 -6.498216e-10
#> beta[2,1]  1.665075e-03  1.076466e-08 -2.490565e-08 -7.737617e-09
#> beta[1,2] -1.546101e-03 -2.394127e-09 -2.717002e-08  2.271935e-08
#> beta[2,2]  8.178095e-03  1.646500e-09  1.075542e-08 -8.224255e-08
#> psi[1,1]   1.646500e-09  1.982450e-08 -3.299143e-09  5.501789e-10
#> psi[2,1]   1.075542e-08 -3.299143e-09  8.842632e-09 -2.854322e-09
#> psi[2,2]  -8.224255e-08  5.501789e-10 -2.854322e-09  1.481806e-08
#> 
converged(fit)
#>    1    2    3    4    5 
#> TRUE TRUE TRUE TRUE TRUE 
confint(fit)
#> $`1`
#>                     est           se          z            p          2.5%
#> mu[1,1]    5.794708e-03 4.716494e-03  1.2286050 2.192200e-01 -0.0034494507
#> mu[2,1]    7.106203e-03 6.516337e-03  1.0905211 2.754837e-01 -0.0056655827
#> beta[1,1]  3.316128e-01 9.411073e-02  3.5236448 4.256545e-04  0.1471591382
#> beta[2,1] -1.976311e-02 9.068063e-02 -0.2179420 8.274743e-01 -0.1974938773
#> beta[1,2]  2.701811e-02 8.853515e-02  0.3051682 7.602381e-01 -0.1465075954
#> beta[2,2]  5.392600e-01 8.505816e-02  6.3398976 2.299180e-10  0.3725490805
#> psi[1,1]   9.953216e-04 1.407784e-04  7.0701288 1.547899e-12  0.0007194010
#> psi[2,1]   6.207966e-05 9.621458e-05  0.6452209 5.187840e-01 -0.0001264975
#> psi[2,2]   9.262859e-04 1.310178e-04  7.0699239 1.550186e-12  0.0006694957
#>                  97.5%
#> mu[1,1]   0.0150388673
#> mu[2,1]   0.0198779880
#> beta[1,1] 0.5160664147
#> beta[2,1] 0.1579676510
#> beta[1,2] 0.2005438117
#> beta[2,2] 0.7059709300
#> psi[1,1]  0.0012712423
#> psi[2,1]  0.0002506568
#> psi[2,2]  0.0011830761
#> 
#> $`2`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0028415738 6.092141e-03 -0.4664327 6.409058e-01 -1.478195e-02
#> mu[2,1]   -0.0199122172 4.595517e-03 -4.3329652 1.471144e-05 -2.891927e-02
#> beta[1,1]  0.5466784932 8.378639e-02  6.5246690 6.815187e-11  3.824602e-01
#> beta[2,1] -0.0201029613 9.704837e-02 -0.2071437 8.358976e-01 -2.103143e-01
#> beta[1,2] -0.0487578580 8.312474e-02 -0.5865626 5.574975e-01 -2.116793e-01
#> beta[2,2]  0.2974501640 9.594100e-02  3.1003448 1.932955e-03  1.094093e-01
#> psi[1,1]   0.0007904391 1.117994e-04  7.0701547 1.547611e-12  5.713163e-04
#> psi[2,1]   0.0001392242 9.234984e-05  1.5075737 1.316637e-01 -4.177817e-05
#> psi[2,2]   0.0010550294 1.492216e-04  7.0702216 1.546865e-12  7.625606e-04
#>                   97.5%
#> mu[1,1]    0.0090988038
#> mu[2,1]   -0.0109051685
#> beta[1,1]  0.7108968097
#> beta[2,1]  0.1701083449
#> beta[1,2]  0.1141636333
#> beta[2,2]  0.4854910606
#> psi[1,1]   0.0010095619
#> psi[2,1]   0.0003202266
#> psi[2,2]   0.0013474983
#> 
#> $`3`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0042622834 0.0063362377 -0.6726836 5.011486e-01 -0.0166810811
#> mu[2,1]   -0.0017317444 0.0066959808 -0.2586244 7.959250e-01 -0.0148556257
#> beta[1,1]  0.5281054349 0.0928684155  5.6865990 1.295943e-08  0.3460866852
#> beta[2,1] -0.3325010443 0.1012572794 -3.2837248 1.024449e-03 -0.5309616651
#> beta[1,2]  0.0108537121 0.0824564702  0.1316296 8.952773e-01 -0.1507579997
#> beta[2,2]  0.3614197704 0.0896268720  4.0324934 5.518816e-05  0.1857543292
#> psi[1,1]   0.0009432482 0.0001332984  7.0762179 1.481419e-12  0.0006819883
#> psi[2,1]  -0.0002017399 0.0001065948 -1.8925877 5.841273e-02 -0.0004106618
#> psi[2,2]   0.0011560434 0.0001635980  7.0663654 1.590442e-12  0.0008353972
#>                   97.5%
#> mu[1,1]    8.156514e-03
#> mu[2,1]    1.139214e-02
#> beta[1,1]  7.101242e-01
#> beta[2,1] -1.340404e-01
#> beta[1,2]  1.724654e-01
#> beta[2,2]  5.370852e-01
#> psi[1,1]   1.204508e-03
#> psi[2,1]   7.181963e-06
#> psi[2,2]   1.476690e-03
#> 
#> $`4`
#>                     est           se           z            p          2.5%
#> mu[1,1]   -1.309553e-02 3.230654e-03 -4.05352145 5.045237e-05 -0.0194274914
#> mu[2,1]    3.261013e-03 6.161660e-03  0.52924258 5.966372e-01 -0.0088156191
#> beta[1,1]  1.608442e-01 9.932742e-02  1.61933349 1.053755e-01 -0.0338339498
#> beta[2,1] -1.218245e-01 1.158509e-01 -1.05156303 2.930001e-01 -0.3488881476
#> beta[1,2] -2.989187e-02 7.395923e-02 -0.40416689 6.860900e-01 -0.1748492925
#> beta[2,2]  4.818154e-01 8.613391e-02  5.59379500 2.221593e-08  0.3129960766
#> psi[1,1]   7.231707e-04 1.022765e-04  7.07074015 1.541095e-12  0.0005227124
#> psi[2,1]   4.352508e-06 8.542323e-05  0.05095228 9.593635e-01 -0.0001630739
#> psi[2,2]   1.007466e-03 1.425017e-04  7.06985058 1.551006e-12  0.0007281678
#>                  97.5%
#> mu[1,1]   -0.006763560
#> mu[2,1]    0.015337645
#> beta[1,1]  0.355522395
#> beta[2,1]  0.105239078
#> beta[1,2]  0.115065550
#> beta[2,2]  0.650634803
#> psi[1,1]   0.000923629
#> psi[2,1]   0.000171779
#> psi[2,2]   0.001286764
#> 
#> $`5`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0011103680 4.599777e-03 -0.2413961 8.092482e-01 -0.0101257647
#> mu[2,1]    0.0033150458 5.363332e-03  0.6180944 5.365131e-01 -0.0071968927
#> beta[1,1]  0.2990589770 9.596337e-02  3.1163869 1.830819e-03  0.1109742374
#> beta[2,1]  0.0348644289 8.981941e-02  0.3881614 6.978966e-01 -0.1411783751
#> beta[1,2] -0.0801678508 9.682228e-02 -0.8279897 4.076763e-01 -0.2699360262
#> beta[2,2]  0.4658907351 9.043282e-02  5.1517883 2.580142e-07  0.2886456684
#> psi[1,1]   0.0009954764 1.407995e-04  7.0701695 1.547446e-12  0.0007195144
#> psi[2,1]  -0.0001656674 9.403527e-05 -1.7617582 7.811015e-02 -0.0003499732
#> psi[2,2]   0.0008606443 1.217295e-04  7.0701396 1.547779e-12  0.0006220590
#>                  97.5%
#> mu[1,1]   7.905029e-03
#> mu[2,1]   1.382698e-02
#> beta[1,1] 4.871437e-01
#> beta[2,1] 2.109072e-01
#> beta[1,2] 1.096003e-01
#> beta[2,2] 6.431358e-01
#> psi[1,1]  1.271438e-03
#> psi[2,1]  1.863833e-05
#> psi[2,2]  1.099230e-03
#> 
plot(fit)










# Fit the model---------------------------------------------------------
# center = FALSE
library(fitVARMxID)
fit <- FitVARMxID(
  data = data,
  observed = paste0("y", seq_len(p)),
  id = "id",
  center = FALSE
)
print(fit)
#> Call:
#> FitVARMxID(data = data, observed = paste0("y", seq_len(p)), id = "id", 
#>     center = FALSE)
#> 
#> Convergence:
#> 100.0%
#> 
#> Estimated parameters per individual.
#>  id     block  parameter to from     est
#>   1 intercept alpha[1,1] y1 <NA>  0.0037
#>   1 intercept alpha[2,1] y2 <NA>  0.0034
#>   1   effects  beta[1,1] y1   y1  0.3316
#>   1   effects  beta[2,1] y2   y1 -0.0198
#>   1   effects  beta[1,2] y1   y2  0.0270
#>   1   effects  beta[2,2] y2   y2  0.5393
#>   1     noise   psi[1,1] y1   y1  0.0010
#>   1     noise   psi[2,1] y2   y1  0.0001
#>   1     noise   psi[2,2] y2   y2  0.0009
#>   2 intercept alpha[1,1] y1 <NA> -0.0023
#>   2 intercept alpha[2,1] y2 <NA> -0.0140
#>   2   effects  beta[1,1] y1   y1  0.5467
#>   2   effects  beta[2,1] y2   y1 -0.0201
#>   2   effects  beta[1,2] y1   y2 -0.0488
#>   2   effects  beta[2,2] y2   y2  0.2975
#>   2     noise   psi[1,1] y1   y1  0.0008
#>   2     noise   psi[2,1] y2   y1  0.0001
#>   2     noise   psi[2,2] y2   y2  0.0011
#>   3 intercept alpha[1,1] y1 <NA> -0.0020
#>   3 intercept alpha[2,1] y2 <NA> -0.0025
#>   3   effects  beta[1,1] y1   y1  0.5281
#>   3   effects  beta[2,1] y2   y1 -0.3325
#>   3   effects  beta[1,2] y1   y2  0.0109
#>   3   effects  beta[2,2] y2   y2  0.3614
#>   3     noise   psi[1,1] y1   y1  0.0009
#>   3     noise   psi[2,1] y2   y1 -0.0002
#>   3     noise   psi[2,2] y2   y2  0.0012
#>   4 intercept alpha[1,1] y1 <NA> -0.0109
#>   4 intercept alpha[2,1] y2 <NA>  0.0001
#>   4   effects  beta[1,1] y1   y1  0.1608
#>   4   effects  beta[2,1] y2   y1 -0.1218
#>   4   effects  beta[1,2] y1   y2 -0.0299
#>   4   effects  beta[2,2] y2   y2  0.4818
#>   4     noise   psi[1,1] y1   y1  0.0007
#>   4     noise   psi[2,1] y2   y1  0.0000
#>   4     noise   psi[2,2] y2   y2  0.0010
#>   5 intercept alpha[1,1] y1 <NA> -0.0005
#>   5 intercept alpha[2,1] y2 <NA>  0.0018
#>   5   effects  beta[1,1] y1   y1  0.2991
#>   5   effects  beta[2,1] y2   y1  0.0349
#>   5   effects  beta[1,2] y1   y2 -0.0802
#>   5   effects  beta[2,2] y2   y2  0.4659
#>   5     noise   psi[1,1] y1   y1  0.0010
#>   5     noise   psi[2,1] y2   y1 -0.0002
#>   5     noise   psi[2,2] y2   y2  0.0009
summary(fit)
#> Call:
#> FitVARMxID(data = data, observed = paste0("y", seq_len(p)), id = "id", 
#>     center = FALSE)
#> 
#> Convergence:
#> 100.0%
#> 
#> Estimated parameters per individual.
#>  id     block  parameter to from     est
#>   1 intercept alpha[1,1] y1 <NA>  0.0037
#>   1 intercept alpha[2,1] y2 <NA>  0.0034
#>   1   effects  beta[1,1] y1   y1  0.3316
#>   1   effects  beta[2,1] y2   y1 -0.0198
#>   1   effects  beta[1,2] y1   y2  0.0270
#>   1   effects  beta[2,2] y2   y2  0.5393
#>   1     noise   psi[1,1] y1   y1  0.0010
#>   1     noise   psi[2,1] y2   y1  0.0001
#>   1     noise   psi[2,2] y2   y2  0.0009
#>   2 intercept alpha[1,1] y1 <NA> -0.0023
#>   2 intercept alpha[2,1] y2 <NA> -0.0140
#>   2   effects  beta[1,1] y1   y1  0.5467
#>   2   effects  beta[2,1] y2   y1 -0.0201
#>   2   effects  beta[1,2] y1   y2 -0.0488
#>   2   effects  beta[2,2] y2   y2  0.2975
#>   2     noise   psi[1,1] y1   y1  0.0008
#>   2     noise   psi[2,1] y2   y1  0.0001
#>   2     noise   psi[2,2] y2   y2  0.0011
#>   3 intercept alpha[1,1] y1 <NA> -0.0020
#>   3 intercept alpha[2,1] y2 <NA> -0.0025
#>   3   effects  beta[1,1] y1   y1  0.5281
#>   3   effects  beta[2,1] y2   y1 -0.3325
#>   3   effects  beta[1,2] y1   y2  0.0109
#>   3   effects  beta[2,2] y2   y2  0.3614
#>   3     noise   psi[1,1] y1   y1  0.0009
#>   3     noise   psi[2,1] y2   y1 -0.0002
#>   3     noise   psi[2,2] y2   y2  0.0012
#>   4 intercept alpha[1,1] y1 <NA> -0.0109
#>   4 intercept alpha[2,1] y2 <NA>  0.0001
#>   4   effects  beta[1,1] y1   y1  0.1608
#>   4   effects  beta[2,1] y2   y1 -0.1218
#>   4   effects  beta[1,2] y1   y2 -0.0299
#>   4   effects  beta[2,2] y2   y2  0.4818
#>   4     noise   psi[1,1] y1   y1  0.0007
#>   4     noise   psi[2,1] y2   y1  0.0000
#>   4     noise   psi[2,2] y2   y2  0.0010
#>   5 intercept alpha[1,1] y1 <NA> -0.0005
#>   5 intercept alpha[2,1] y2 <NA>  0.0018
#>   5   effects  beta[1,1] y1   y1  0.2991
#>   5   effects  beta[2,1] y2   y1  0.0349
#>   5   effects  beta[1,2] y1   y2 -0.0802
#>   5   effects  beta[2,2] y2   y2  0.4659
#>   5     noise   psi[1,1] y1   y1  0.0010
#>   5     noise   psi[2,1] y2   y1 -0.0002
#>   5     noise   psi[2,2] y2   y2  0.0009
coef(fit)
#> $`1`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#>  3.681113e-03  3.388633e-03  3.316128e-01 -1.976311e-02  2.701811e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  5.392600e-01  9.953216e-04  6.207966e-05  9.262859e-04 
#> 
#> $`2`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0022590236 -0.0140464491  0.5466784933 -0.0201029609 -0.0487578582 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.2974501651  0.0007904391  0.0001392242  0.0010550295 
#> 
#> $`3`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0019925643 -0.0025230684  0.5281054861 -0.3325010259  0.0108537074 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.3614197821  0.0009432483 -0.0002017400  0.0011560434 
#> 
#> $`4`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -1.089166e-02  9.437631e-05  1.608479e-01 -1.218304e-01 -2.989201e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  4.818154e-01  7.231711e-04  4.354433e-06  1.007466e-03 
#> 
#> $`5`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0005130395  0.0018096495  0.2990566796  0.0348620022 -0.0801683251 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.4658898986  0.0009954749 -0.0001656666  0.0008606358 
#> 
vcov(fit)
#> $`1`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  1.041604e-05  6.394373e-07 -5.053008e-05  1.064779e-06
#> alpha[2,1]  6.394373e-07  9.499929e-06 -2.801191e-06 -4.336081e-05
#> beta[1,1]  -5.053008e-05 -2.801191e-06  8.856829e-03  5.016226e-04
#> beta[2,1]   1.064779e-06 -4.336081e-05  5.016226e-04  8.222976e-03
#> beta[1,2]  -4.233849e-05 -5.314621e-06 -6.328810e-04 -5.460700e-05
#> beta[2,2]  -2.534513e-06 -3.652722e-05 -3.585432e-05 -5.711767e-04
#> psi[1,1]    3.364471e-10  1.979225e-10 -6.470746e-08 -2.599335e-09
#> psi[2,1]    1.039470e-09  9.394373e-10 -1.344952e-08 -4.601783e-08
#> psi[2,2]    2.107829e-10  4.625783e-10 -2.213623e-09  1.290044e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -4.233849e-05 -2.534513e-06  3.364471e-10  1.039470e-09
#> alpha[2,1] -5.314621e-06 -3.652722e-05  1.979225e-10  9.394373e-10
#> beta[1,1]  -6.328810e-04 -3.585432e-05 -6.470746e-08 -1.344952e-08
#> beta[2,1]  -5.460700e-05 -5.711767e-04 -2.599335e-09 -4.601783e-08
#> beta[1,2]   7.838473e-03  4.374939e-04 -2.269056e-09 -4.237818e-08
#> beta[2,2]   4.374939e-04  7.234890e-03  3.311908e-09  1.103712e-08
#> psi[1,1]   -2.269056e-09  3.311908e-09  1.981857e-08  1.237245e-09
#> psi[2,1]   -4.237818e-08  1.103712e-08  1.237245e-09  9.257246e-09
#> psi[2,2]   -6.457617e-09 -1.024723e-07  7.716144e-11  1.150914e-09
#>                 psi[2,2]
#> alpha[1,1]  2.107829e-10
#> alpha[2,1]  4.625783e-10
#> beta[1,1]  -2.213623e-09
#> beta[2,1]   1.290044e-09
#> beta[1,2]  -6.457617e-09
#> beta[2,2]  -1.024723e-07
#> psi[1,1]    7.716144e-11
#> psi[2,1]    1.150914e-09
#> psi[2,2]    1.716566e-08
#> 
#> $`2`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  1.032521e-05  1.895313e-06  4.490721e-06 -4.443323e-07
#> alpha[2,1]  1.895313e-06  1.388426e-05  4.920378e-07  3.214699e-06
#> beta[1,1]   4.490721e-06  4.920378e-07  7.020160e-03  1.240256e-03
#> beta[2,1]  -4.443323e-07  3.214699e-06  1.240256e-03  9.418386e-03
#> beta[1,2]   1.328073e-04  2.597334e-05 -7.462438e-04 -1.528442e-04
#> beta[2,2]   2.323196e-05  1.760430e-04 -1.318085e-04 -9.992958e-04
#> psi[1,1]   -1.468701e-10  2.920437e-10 -8.318409e-08 -4.759712e-09
#> psi[2,1]   -5.844269e-10  6.452988e-10 -1.542610e-09 -3.006156e-08
#> psi[2,2]   -1.357707e-10 -1.336269e-09 -2.309222e-10 -5.640459e-10
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1]  1.328073e-04  2.323196e-05 -1.468701e-10 -5.844269e-10
#> alpha[2,1]  2.597334e-05  1.760430e-04  2.920437e-10  6.452988e-10
#> beta[1,1]  -7.462438e-04 -1.318085e-04 -8.318409e-08 -1.542610e-09
#> beta[2,1]  -1.528442e-04 -9.992958e-04 -4.759712e-09 -3.006156e-08
#> beta[1,2]   6.909722e-03  1.212499e-03 -5.442133e-10 -4.177017e-08
#> beta[2,2]   1.212499e-03  9.204675e-03 -6.676213e-10 -4.393096e-09
#> psi[1,1]   -5.442133e-10 -6.676213e-10  1.249911e-08  2.199561e-09
#> psi[2,1]   -4.177017e-08 -4.393096e-09  2.199561e-09  8.528494e-09
#> psi[2,2]   -4.990877e-09 -6.171607e-08  3.881019e-10  2.938913e-09
#>                 psi[2,2]
#> alpha[1,1] -1.357707e-10
#> alpha[2,1] -1.336269e-09
#> beta[1,1]  -2.309222e-10
#> beta[2,1]  -5.640459e-10
#> beta[1,2]  -4.990877e-09
#> beta[2,2]  -6.171607e-08
#> psi[1,1]    3.881019e-10
#> psi[2,1]    2.938913e-09
#> psi[2,2]    2.226707e-08
#> 
#> $`3`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.428509e-06 -2.010191e-06  3.931342e-05 -8.901023e-06
#> alpha[2,1] -2.010191e-06  1.178478e-05 -1.526296e-05  5.685438e-05
#> beta[1,1]   3.931342e-05 -1.526296e-05  8.624543e-03 -1.818945e-03
#> beta[2,1]  -8.901023e-06  5.685438e-05 -1.818945e-03  1.025304e-02
#> beta[1,2]   2.713960e-05 -1.585640e-05  2.783359e-03 -5.998132e-04
#> beta[2,2]  -6.235064e-06  3.202401e-05 -6.214276e-04  3.312017e-03
#> psi[1,1]   -1.087440e-09  5.406472e-10 -8.826095e-08  6.929760e-08
#> psi[2,1]   -1.890649e-09 -3.577341e-09  1.363731e-07 -6.765460e-08
#> psi[2,2]    1.632563e-09  1.092519e-09 -8.094427e-08  6.963582e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1]  2.713960e-05 -6.235064e-06 -1.087440e-09 -1.890649e-09
#> alpha[2,1] -1.585640e-05  3.202401e-05  5.406472e-10 -3.577341e-09
#> beta[1,1]   2.783359e-03 -6.214276e-04 -8.826095e-08  1.363731e-07
#> beta[2,1]  -5.998132e-04  3.312017e-03  6.929760e-08 -6.765460e-08
#> beta[1,2]   6.799070e-03 -1.494257e-03 -1.226506e-08  2.840586e-08
#> beta[2,2]  -1.494257e-03  8.032976e-03  3.710347e-09  4.544898e-09
#> psi[1,1]   -1.226506e-08  3.710347e-09  1.776846e-08 -3.803108e-09
#> psi[2,1]    2.840586e-08  4.544898e-09 -3.803108e-09  1.136245e-08
#> psi[2,2]   -5.265983e-09 -7.607306e-08  8.297793e-10 -4.702799e-09
#>                 psi[2,2]
#> alpha[1,1]  1.632563e-09
#> alpha[2,1]  1.092519e-09
#> beta[1,1]  -8.094427e-08
#> beta[2,1]   6.963582e-09
#> beta[1,2]  -5.265983e-09
#> beta[2,2]  -7.607306e-08
#> psi[1,1]    8.297793e-10
#> psi[2,1]   -4.702799e-09
#> psi[2,2]    2.676431e-08
#> 
#> $`4`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.037925e-06  5.976708e-08  1.324657e-04 -9.172743e-07
#> alpha[2,1]  5.976708e-08  1.220639e-05  1.228553e-06  1.729148e-04
#> beta[1,1]   1.324657e-04  1.228553e-06  9.865942e-03  3.421064e-05
#> beta[2,1]  -9.172743e-07  1.729148e-04  3.421064e-05  1.342143e-02
#> beta[1,2]  -1.461561e-05  3.636234e-06  2.406011e-04 -2.775399e-05
#> beta[2,2]  -8.783476e-08 -2.074477e-05 -3.518109e-06  3.344296e-04
#> psi[1,1]   -1.129057e-10  5.658288e-10 -1.922467e-08  1.714255e-08
#> psi[2,1]    3.104207e-10 -2.320482e-09  6.733185e-09 -4.759476e-08
#> psi[2,2]   -3.237362e-10 -1.740477e-10 -6.774046e-09  2.543474e-10
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -1.461561e-05 -8.783476e-08 -1.129057e-10  3.104207e-10
#> alpha[2,1]  3.636234e-06 -2.074477e-05  5.658288e-10 -2.320482e-09
#> beta[1,1]   2.406011e-04 -3.518109e-06 -1.922467e-08  6.733185e-09
#> beta[2,1]  -2.775399e-05  3.344296e-04  1.714255e-08 -4.759476e-08
#> beta[1,2]   5.469971e-03  1.497446e-05  1.079425e-08 -6.118042e-08
#> beta[2,2]   1.497446e-05  7.419047e-03 -1.701852e-09  1.858512e-08
#> psi[1,1]    1.079425e-08 -1.701852e-09  1.046051e-08  6.378777e-11
#> psi[2,1]   -6.118042e-08  1.858512e-08  6.378777e-11  7.297133e-09
#> psi[2,2]   -7.500684e-09 -9.163103e-08  1.160037e-12  9.082939e-11
#>                 psi[2,2]
#> alpha[1,1] -3.237362e-10
#> alpha[2,1] -1.740477e-10
#> beta[1,1]  -6.774046e-09
#> beta[2,1]   2.543474e-10
#> beta[1,2]  -7.500684e-09
#> beta[2,2]  -9.163103e-08
#> psi[1,1]    1.160037e-12
#> psi[2,1]    9.082939e-11
#> psi[2,2]    2.030672e-08
#> 
#> $`5`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.968765e-06 -1.649481e-06  3.243369e-06 -5.834361e-06
#> alpha[2,1] -1.649481e-06  8.582763e-06 -5.970010e-07  3.749463e-06
#> beta[1,1]   3.243369e-06 -5.970010e-07  9.208955e-03 -1.527446e-03
#> beta[2,1]  -5.834361e-06  3.749463e-06 -1.527446e-03  8.067446e-03
#> beta[1,2]  -2.883280e-05  4.309158e-06  1.910781e-03 -3.231549e-04
#> beta[2,2]   4.102748e-06 -2.945767e-05 -3.160643e-04  1.665061e-03
#> psi[1,1]   -1.882768e-10 -1.905605e-12 -6.113309e-08  1.077727e-08
#> psi[2,1]   -6.861782e-10 -2.632182e-10  1.336250e-08 -2.492222e-08
#> psi[2,2]    3.084088e-10  3.771732e-10 -6.413827e-10 -7.782765e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -2.883280e-05  4.102748e-06 -1.882768e-10 -6.861782e-10
#> alpha[2,1]  4.309158e-06 -2.945767e-05 -1.905605e-12 -2.632182e-10
#> beta[1,1]   1.910781e-03 -3.160643e-04 -6.113309e-08  1.336250e-08
#> beta[2,1]  -3.231549e-04  1.665061e-03  1.077727e-08 -2.492222e-08
#> beta[1,2]   9.374542e-03 -1.546093e-03 -2.403145e-09 -2.717624e-08
#> beta[2,2]  -1.546093e-03  8.178012e-03  1.648205e-09  1.075495e-08
#> psi[1,1]   -2.403145e-09  1.648205e-09  1.982441e-08 -3.299117e-09
#> psi[2,1]   -2.717624e-08  1.075495e-08 -3.299117e-09  8.842518e-09
#> psi[2,2]    2.272116e-08 -8.225604e-08  5.501723e-10 -2.854267e-09
#>                 psi[2,2]
#> alpha[1,1]  3.084088e-10
#> alpha[2,1]  3.771732e-10
#> beta[1,1]  -6.413827e-10
#> beta[2,1]  -7.782765e-09
#> beta[1,2]   2.272116e-08
#> beta[2,2]  -8.225604e-08
#> psi[1,1]    5.501723e-10
#> psi[2,1]   -2.854267e-09
#> psi[2,2]    1.481763e-08
#> 
converged(fit)
#>    1    2    3    4    5 
#> TRUE TRUE TRUE TRUE TRUE 
confint(fit)
#> $`1`
#>                      est           se          z            p          2.5%
#> alpha[1,1]  3.681113e-03 3.227389e-03  1.1405855 2.540425e-01 -0.0026444529
#> alpha[2,1]  3.388633e-03 3.082195e-03  1.0994219 2.715841e-01 -0.0026523589
#> beta[1,1]   3.316128e-01 9.411073e-02  3.5236448 4.256545e-04  0.1471591383
#> beta[2,1]  -1.976311e-02 9.068063e-02 -0.2179420 8.274743e-01 -0.1974938773
#> beta[1,2]   2.701811e-02 8.853515e-02  0.3051682 7.602381e-01 -0.1465075951
#> beta[2,2]   5.392600e-01 8.505816e-02  6.3398976 2.299180e-10  0.3725490805
#> psi[1,1]    9.953216e-04 1.407784e-04  7.0701288 1.547899e-12  0.0007194010
#> psi[2,1]    6.207966e-05 9.621458e-05  0.6452209 5.187840e-01 -0.0001264975
#> psi[2,2]    9.262859e-04 1.310178e-04  7.0699239 1.550186e-12  0.0006694957
#>                   97.5%
#> alpha[1,1] 0.0100066787
#> alpha[2,1] 0.0094296254
#> beta[1,1]  0.5160664146
#> beta[2,1]  0.1579676511
#> beta[1,2]  0.2005438122
#> beta[2,2]  0.7059709302
#> psi[1,1]   0.0012712423
#> psi[2,1]   0.0002506568
#> psi[2,2]   0.0011830761
#> 
#> $`2`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0022590236 3.213286e-03 -0.7030259 4.820396e-01 -8.556949e-03
#> alpha[2,1] -0.0140464491 3.726159e-03 -3.7696856 1.634533e-04 -2.134959e-02
#> beta[1,1]   0.5466784933 8.378639e-02  6.5246690 6.815187e-11  3.824602e-01
#> beta[2,1]  -0.0201029609 9.704837e-02 -0.2071437 8.358976e-01 -2.103143e-01
#> beta[1,2]  -0.0487578582 8.312474e-02 -0.5865626 5.574975e-01 -2.116793e-01
#> beta[2,2]   0.2974501651 9.594100e-02  3.1003448 1.932955e-03  1.094093e-01
#> psi[1,1]    0.0007904391 1.117994e-04  7.0701547 1.547611e-12  5.713163e-04
#> psi[2,1]    0.0001392242 9.234984e-05  1.5075737 1.316637e-01 -4.177817e-05
#> psi[2,2]    0.0010550295 1.492216e-04  7.0702216 1.546865e-12  7.625606e-04
#>                    97.5%
#> alpha[1,1]  0.0040389020
#> alpha[2,1] -0.0067433111
#> beta[1,1]   0.7108968098
#> beta[2,1]   0.1701083449
#> beta[1,2]   0.1141636333
#> beta[2,2]   0.4854910615
#> psi[1,1]    0.0010095619
#> psi[2,1]    0.0003202266
#> psi[2,2]    0.0013474983
#> 
#> $`3`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0019925643 0.0030705878 -0.6489195 5.163904e-01 -0.0080108057
#> alpha[2,1] -0.0025230684 0.0034328962 -0.7349679 4.623591e-01 -0.0092514213
#> beta[1,1]   0.5281054861 0.0928684185  5.6865993 1.295940e-08  0.3460867306
#> beta[2,1]  -0.3325010259 0.1012572779 -3.2837247 1.024449e-03 -0.5309616438
#> beta[1,2]   0.0108537074 0.0824564731  0.1316295 8.952773e-01 -0.1507580101
#> beta[2,2]   0.3614197821 0.0896268714  4.0324936 5.518813e-05  0.1857543420
#> psi[1,1]    0.0009432483 0.0001332984  7.0762177 1.481421e-12  0.0006819883
#> psi[2,1]   -0.0002017400 0.0001065948 -1.8925877 5.841271e-02 -0.0004106619
#> psi[2,2]    0.0011560434 0.0001635980  7.0663655 1.590442e-12  0.0008353972
#>                    97.5%
#> alpha[1,1]  4.025677e-03
#> alpha[2,1]  4.205285e-03
#> beta[1,1]   7.101242e-01
#> beta[2,1]  -1.340404e-01
#> beta[1,2]   1.724654e-01
#> beta[2,2]   5.370852e-01
#> psi[1,1]    1.204508e-03
#> psi[2,1]    7.181955e-06
#> psi[2,2]    1.476690e-03
#> 
#> $`4`
#>                      est           se           z            p          2.5%
#> alpha[1,1] -1.089166e-02 3.006314e-03 -3.62292842 2.912864e-04 -0.0167839288
#> alpha[2,1]  9.437631e-05 3.493765e-03  0.02701278 9.784495e-01 -0.0067532767
#> beta[1,1]   1.608479e-01 9.932745e-02  1.61937030 1.053676e-01 -0.0338303025
#> beta[2,1]  -1.218304e-01 1.158509e-01 -1.05161362 2.929769e-01 -0.3488939047
#> beta[1,2]  -2.989201e-02 7.395925e-02 -0.40416863 6.860887e-01 -0.1748494769
#> beta[2,2]   4.818154e-01 8.613389e-02  5.59379587 2.221581e-08  0.3129960723
#> psi[1,1]    7.231711e-04 1.022766e-04  7.07073800 1.541119e-12  0.0005227126
#> psi[2,1]    4.354433e-06 8.542326e-05  0.05097479 9.593456e-01 -0.0001630721
#> psi[2,2]    1.007466e-03 1.425016e-04  7.06985226 1.550987e-12  0.0007281675
#>                    97.5%
#> alpha[1,1] -0.0049993936
#> alpha[2,1]  0.0069420293
#> beta[1,1]   0.3555261485
#> beta[2,1]   0.1052331851
#> beta[1,2]   0.1150654585
#> beta[2,2]   0.6506347130
#> psi[1,1]    0.0009236296
#> psi[2,1]    0.0001717809
#> psi[2,2]    0.0012867636
#> 
#> $`5`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0005130395 3.157335e-03 -0.1624913 8.709190e-01 -0.0067013026
#> alpha[2,1]  0.0018096495 2.929635e-03  0.6177047 5.367700e-01 -0.0039323303
#> beta[1,1]   0.2990566796 9.596330e-02  3.1163651 1.830954e-03  0.1109720685
#> beta[2,1]   0.0348620022 8.981896e-02  0.3881363 6.979151e-01 -0.1411799277
#> beta[1,2]  -0.0801683251 9.682222e-02 -0.8279951 4.076733e-01 -0.2699363837
#> beta[2,2]   0.4658898986 9.043236e-02  5.1518051 2.579911e-07  0.2886457285
#> psi[1,1]    0.0009954749 1.407992e-04  7.0701747 1.547387e-12  0.0007195136
#> psi[2,1]   -0.0001656666 9.403467e-05 -1.7617610 7.810968e-02 -0.0003499712
#> psi[2,2]    0.0008606358 1.217277e-04  7.0701741 1.547394e-12  0.0006220540
#>                   97.5%
#> alpha[1,1] 5.675224e-03
#> alpha[2,1] 7.551629e-03
#> beta[1,1]  4.871413e-01
#> beta[2,1]  2.109039e-01
#> beta[1,2]  1.095997e-01
#> beta[2,2]  6.431341e-01
#> psi[1,1]   1.271436e-03
#> psi[2,1]   1.863795e-05
#> psi[2,2]   1.099218e-03
#> 
plot(fit)









# }
```
