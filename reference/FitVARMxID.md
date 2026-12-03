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
  equation. When `center = TRUE`, `alpha` is implied and the set-point
  `mu` is estimated. When `center = FALSE`, `alpha` is estimated and
  `mu` is implied.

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
  squares when elements of `beta` are fixed), which is maximum
  likelihood conditional on the first observation. Only pairs of rows
  \\(t\\) and \\(t - 1\\) complete on every observed variable are used;
  with missing data, `method = "ml"`, which uses partially observed
  rows, is recommended. `method = "ols"` supports `ct = FALSE`,
  `theta_fixed = TRUE` with `theta_d_values = NULL`, `nu_fixed = TRUE`,
  `mu` or `alpha` free or fixed as a whole, free or fixed elements of
  `beta`, and a free `psi` (full or diagonal); other options stop with
  an error. The sampling covariance matrix is the inverse of the
  conditional information matrix (the delta method for `mu`); with
  `se = "small"`, the small-sample (HC3-type) sandwich. An `id` is
  reported as not converged when it has fewer than \\(k + 2\\) pairs of
  complete rows. A `beta` estimate that is not stable is reported with a
  warning. The -2 log-likelihood (`-2LL`) is conditional and not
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
  1}\\) over pairs of complete rows for `beta`, `alpha`, and `psi`, the
  person means for `mu`, corrected Yule-Walker estimates when `theta` is
  estimated, and, when `ct = TRUE`, the drift matrix and diffusion
  matrix implied by these estimates and the mean time interval. Starting
  values are projected to the stable region and kept inside the bounds.
  An `id` with fewer than \\(k + 2\\) pairs of complete rows, where
  \\(k\\) is the number of observed variables, uses the default starting
  values. The fit starts with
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
  .91 to .95). `"robust"` (the OpenMx sandwich) is deprecated: with a
  single time series it is too small (.37 to .72 of the empirical
  standard deviation in the same study), so `"model"` is used with a
  warning.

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

  Deprecated arguments of fitVARMxID 1.0.7 and earlier (`beta_free`,
  `psi_diag`, `psi_d_values`, `robust`, `seed`, ...). They work as
  before, with a warning that names each one and its replacement, and
  are removed in the release after 1.1.0. An old and a new argument for
  the same block is an error.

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
  of pairs of complete rows (`n`), and whether `beta` is stable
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
#> -0.0028415738 -0.0199122172  0.5466784932 -0.0201029611 -0.0487578579 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.2974501640  0.0007904391  0.0001392242  0.0010550294 
#> 
#> $`3`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0042622834 -0.0017317444  0.5281054351 -0.3325010444  0.0108537124 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.3614197701  0.0009432482 -0.0002017399  0.0011560434 
#> 
#> $`4`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -1.309553e-02  3.261013e-03  1.608442e-01 -1.218245e-01 -2.989187e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  4.818154e-01  7.231707e-04  4.352509e-06  1.007466e-03 
#> 
#> $`5`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0011103680  0.0033150458  0.2990589774  0.0348644291 -0.0801678505 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.4658907353  0.0009954764 -0.0001656674  0.0008606443 
#> 
vcov(fit)
#> $`1`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    2.224532e-05  2.743981e-06 -5.545679e-06  5.372421e-06  1.426040e-05
#> mu[2,1]    2.743981e-06  4.246264e-05 -8.499495e-08  2.690252e-07 -6.085398e-06
#> beta[1,1] -5.545679e-06 -8.499495e-08  8.856646e-03  5.015747e-04 -6.327641e-04
#> beta[2,1]  5.372421e-06  2.690252e-07  5.015747e-04  8.222976e-03 -5.459666e-05
#> beta[1,2]  1.426040e-05 -6.085398e-06 -6.327641e-04 -5.459666e-05  7.838306e-03
#> beta[2,2]  1.561901e-06  2.505696e-05 -3.580777e-05 -5.711479e-04  4.375484e-04
#> psi[1,1]  -6.352675e-11  4.505869e-10 -6.469559e-08 -2.624277e-09 -2.275135e-09
#> psi[2,1]   1.053203e-09  1.586236e-09 -1.336701e-08 -4.601494e-08 -4.223467e-08
#> psi[2,2]   2.046229e-10 -5.691371e-10 -2.213696e-09  1.244493e-09 -6.470439e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]    1.561901e-06 -6.352675e-11  1.053203e-09  2.046229e-10
#> mu[2,1]    2.505696e-05  4.505869e-10  1.586236e-09 -5.691371e-10
#> beta[1,1] -3.580777e-05 -6.469559e-08 -1.336701e-08 -2.213696e-09
#> beta[2,1] -5.711479e-04 -2.624277e-09 -4.601494e-08  1.244493e-09
#> beta[1,2]  4.375484e-04 -2.275135e-09 -4.223467e-08 -6.470439e-09
#> beta[2,2]  7.234789e-03  3.297187e-09  1.121172e-08 -1.024612e-07
#> psi[1,1]   3.297187e-09  1.981855e-08  1.237304e-09  7.716086e-11
#> psi[2,1]   1.121172e-08  1.237304e-09  9.256911e-09  1.150872e-09
#> psi[2,2]  -1.024612e-07  7.716086e-11  1.150872e-09  1.716566e-08
#> 
#> $`2`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    3.711418e-05  1.027996e-06 -1.260771e-06 -1.485940e-06 -6.233817e-06
#> mu[2,1]    1.027996e-06  2.111878e-05 -5.443470e-07 -5.153087e-06  3.401071e-06
#> beta[1,1] -1.260771e-06 -5.443470e-07  7.020176e-03  1.240194e-03 -7.462776e-04
#> beta[2,1] -1.485940e-06 -5.153087e-06  1.240194e-03  9.418100e-03 -1.527850e-04
#> beta[1,2] -6.233817e-06  3.401071e-06 -7.462776e-04 -1.527850e-04  6.909686e-03
#> beta[2,2] -5.118303e-07 -6.251941e-06 -1.317386e-04 -9.990457e-04  1.212422e-03
#> psi[1,1]   1.731527e-10  4.489876e-10 -8.318924e-08 -4.770047e-09 -5.433723e-10
#> psi[2,1]   4.319133e-10  1.152086e-09 -1.639204e-09 -2.996720e-08 -4.177987e-08
#> psi[2,2]  -6.248173e-11 -1.488202e-10 -2.635851e-10 -5.382152e-10 -5.007705e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -5.118303e-07  1.731527e-10  4.319133e-10 -6.248173e-11
#> mu[2,1]   -6.251941e-06  4.489876e-10  1.152086e-09 -1.488202e-10
#> beta[1,1] -1.317386e-04 -8.318924e-08 -1.639204e-09 -2.635851e-10
#> beta[2,1] -9.990457e-04 -4.770047e-09 -2.996720e-08 -5.382152e-10
#> beta[1,2]  1.212422e-03 -5.433723e-10 -4.177987e-08 -5.007705e-09
#> beta[2,2]  9.204289e-03 -6.422430e-10 -4.319382e-09 -6.168217e-08
#> psi[1,1]  -6.422430e-10  1.249909e-08  2.199576e-09  3.881159e-10
#> psi[2,1]  -4.319382e-09  2.199576e-09  8.528147e-09  2.938805e-09
#> psi[2,2]  -6.168217e-08  3.881159e-10  2.938805e-09  2.226702e-08
#> 
#> $`3`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    4.014791e-05 -2.654772e-05 -4.975888e-06  3.445467e-08  6.951659e-06
#> mu[2,1]   -2.654772e-05  4.483617e-05 -7.483951e-06  1.159837e-05 -2.039465e-05
#> beta[1,1] -4.975888e-06 -7.483951e-06  8.624402e-03 -1.818891e-03  2.783387e-03
#> beta[2,1]  3.445467e-08  1.159837e-05 -1.818891e-03  1.025330e-02 -5.999305e-04
#> beta[1,2]  6.951659e-06 -2.039465e-05  2.783387e-03 -5.999305e-04  6.799176e-03
#> beta[2,2] -1.948972e-06  7.272921e-06 -6.212819e-04  3.312095e-03 -1.494249e-03
#> psi[1,1]  -1.436171e-09  1.121873e-09 -8.826951e-08  6.923803e-08 -1.230879e-08
#> psi[2,1]  -5.397378e-09 -2.352106e-09  1.363975e-07 -6.777601e-08  2.831785e-08
#> psi[2,2]   4.202905e-09 -3.178659e-10 -8.093874e-08  6.969072e-09 -5.253601e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -1.948972e-06 -1.436171e-09 -5.397378e-09  4.202905e-09
#> mu[2,1]    7.272921e-06  1.121873e-09 -2.352106e-09 -3.178659e-10
#> beta[1,1] -6.212819e-04 -8.826951e-08  1.363975e-07 -8.093874e-08
#> beta[2,1]  3.312095e-03  6.923803e-08 -6.777601e-08  6.969072e-09
#> beta[1,2] -1.494249e-03 -1.230879e-08  2.831785e-08 -5.253601e-09
#> beta[2,2]  8.032900e-03  3.707881e-09  4.571270e-09 -7.610074e-08
#> psi[1,1]   3.707881e-09  1.776848e-08 -3.803153e-09  8.297652e-10
#> psi[2,1]   4.571270e-09 -3.803153e-09  1.136257e-08 -4.702840e-09
#> psi[2,2]  -7.610074e-08  8.297652e-10 -4.702840e-09  2.676434e-08
#> 
#> $`4`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    1.043713e-05 -3.604408e-06  4.814650e-06 -1.627673e-06 -1.951301e-07
#> mu[2,1]   -3.604408e-06  3.796606e-05  3.510010e-07 -3.005757e-06  7.858388e-06
#> beta[1,1]  4.814650e-06  3.510010e-07  9.866429e-03  3.394486e-05  2.403929e-04
#> beta[2,1] -1.627673e-06 -3.005757e-06  3.394486e-05  1.342183e-02 -2.791617e-05
#> beta[1,2] -1.951301e-07  7.858388e-06  2.403929e-04 -2.791617e-05  5.470072e-03
#> beta[2,2]  7.292062e-08 -1.813772e-06 -3.691564e-06  3.342626e-04  1.486108e-05
#> psi[1,1]   1.859225e-10  6.040471e-10 -1.935654e-08  1.709417e-08  1.076524e-08
#> psi[2,1]   1.407571e-10 -3.193382e-09  6.487842e-09 -4.785071e-08 -6.134790e-08
#> psi[2,2]  -2.788010e-10 -8.535863e-10 -6.864999e-09  3.845076e-10 -7.499612e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]    7.292062e-08  1.859225e-10  1.407571e-10 -2.788010e-10
#> mu[2,1]   -1.813772e-06  6.040471e-10 -3.193382e-09 -8.535863e-10
#> beta[1,1] -3.691564e-06 -1.935654e-08  6.487842e-09 -6.864999e-09
#> beta[2,1]  3.342626e-04  1.709417e-08 -4.785071e-08  3.845076e-10
#> beta[1,2]  1.486108e-05  1.076524e-08 -6.134790e-08 -7.499612e-09
#> beta[2,2]  7.419240e-03 -1.731573e-09  1.845481e-08 -9.165280e-08
#> psi[1,1]  -1.731573e-09  1.046050e-08  6.370861e-11  1.155199e-12
#> psi[2,1]   1.845481e-08  6.370861e-11  7.297568e-09  9.070795e-11
#> psi[2,2]  -9.165280e-08  1.155199e-12  9.070795e-11  2.030675e-08
#> 
#> $`5`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    2.115795e-05 -6.312472e-06 -9.188275e-07 -7.449681e-06  2.701806e-07
#> mu[2,1]   -6.312472e-06  2.876534e-05  3.472107e-08  9.724068e-08 -8.259868e-07
#> beta[1,1] -9.188275e-07  3.472107e-08  9.209112e-03 -1.527449e-03  1.910699e-03
#> beta[2,1] -7.449681e-06  9.724068e-08 -1.527449e-03  8.067536e-03 -3.230960e-04
#> beta[1,2]  2.701806e-07 -8.259868e-07  1.910699e-03 -3.230960e-04  9.374424e-03
#> beta[2,2] -5.845216e-08 -7.868417e-06 -3.159824e-04  1.665046e-03 -1.546000e-03
#> psi[1,1]  -1.656482e-10 -2.957205e-11 -6.106568e-08  1.078826e-08 -2.332543e-09
#> psi[2,1]  -1.084749e-09 -4.363321e-10  1.330559e-08 -2.485749e-08 -2.714780e-08
#> psi[2,2]   5.232117e-10  2.351659e-10 -6.298580e-10 -7.715171e-09  2.274270e-08
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -5.845216e-08 -1.656482e-10 -1.084749e-09  5.232117e-10
#> mu[2,1]   -7.868417e-06 -2.957205e-11 -4.363321e-10  2.351659e-10
#> beta[1,1] -3.159824e-04 -6.106568e-08  1.330559e-08 -6.298580e-10
#> beta[2,1]  1.665046e-03  1.078826e-08 -2.485749e-08 -7.715171e-09
#> beta[1,2] -1.546000e-03 -2.332543e-09 -2.714780e-08  2.274270e-08
#> beta[2,2]  8.178087e-03  1.633293e-09  1.088768e-08 -8.226833e-08
#> psi[1,1]   1.633293e-09  1.982450e-08 -3.299128e-09  5.501885e-10
#> psi[2,1]   1.088768e-08 -3.299128e-09  8.842608e-09 -2.854290e-09
#> psi[2,2]  -8.226833e-08  5.501885e-10 -2.854290e-09  1.481804e-08
#> 
converged(fit)
#>    1    2    3    4    5 
#> TRUE TRUE TRUE TRUE TRUE 
confint(fit)
#> $`1`
#>                     est           se          z            p          2.5%
#> mu[1,1]    5.794708e-03 4.716494e-03  1.2286050 2.192199e-01 -0.0034494505
#> mu[2,1]    7.106203e-03 6.516337e-03  1.0905211 2.754837e-01 -0.0056655826
#> beta[1,1]  3.316128e-01 9.410975e-02  3.5236813 4.255959e-04  0.1471610479
#> beta[2,1] -1.976311e-02 9.068063e-02 -0.2179420 8.274743e-01 -0.1974938797
#> beta[1,2]  2.701811e-02 8.853421e-02  0.3051714 7.602356e-01 -0.1465057554
#> beta[2,2]  5.392600e-01 8.505756e-02  6.3399419 2.298518e-10  0.3725502458
#> psi[1,1]   9.953216e-04 1.407784e-04  7.0701312 1.547873e-12  0.0007194011
#> psi[2,1]   6.207966e-05 9.621284e-05  0.6452326 5.187765e-01 -0.0001264940
#> psi[2,2]   9.262859e-04 1.310178e-04  7.0699240 1.550186e-12  0.0006694957
#>                  97.5%
#> mu[1,1]   0.0150388672
#> mu[2,1]   0.0198779880
#> beta[1,1] 0.5160645051
#> beta[2,1] 0.1579676535
#> beta[1,2] 0.2005419718
#> beta[2,2] 0.7059697647
#> psi[1,1]  0.0012712422
#> psi[2,1]  0.0002506534
#> psi[2,2]  0.0011830761
#> 
#> $`2`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0028415738 6.092141e-03 -0.4664327 6.409058e-01 -1.478195e-02
#> mu[2,1]   -0.0199122172 4.595517e-03 -4.3329654 1.471142e-05 -2.891927e-02
#> beta[1,1]  0.5466784932 8.378649e-02  6.5246617 6.815520e-11  3.824600e-01
#> beta[2,1] -0.0201029611 9.704690e-02 -0.2071469 8.358952e-01 -2.103114e-01
#> beta[1,2] -0.0487578579 8.312452e-02 -0.5865641 5.574965e-01 -2.116789e-01
#> beta[2,2]  0.2974501640 9.593898e-02  3.1004098 1.932531e-03  1.094132e-01
#> psi[1,1]   0.0007904391 1.117993e-04  7.0701593 1.547559e-12  5.713164e-04
#> psi[2,1]   0.0001392242 9.234797e-05  1.5076043 1.316558e-01 -4.177449e-05
#> psi[2,2]   0.0010550294 1.492214e-04  7.0702303 1.546768e-12  7.625609e-04
#>                   97.5%
#> mu[1,1]    0.0090988032
#> mu[2,1]   -0.0109051689
#> beta[1,1]  0.7108969939
#> beta[2,1]  0.1701054640
#> beta[1,2]  0.1141632088
#> beta[2,2]  0.4854871169
#> psi[1,1]   0.0010095617
#> psi[2,1]   0.0003202229
#> psi[2,2]   0.0013474980
#> 
#> $`3`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0042622834 0.0063362381 -0.6726836 5.011486e-01 -0.0166810818
#> mu[2,1]   -0.0017317444 0.0066959813 -0.2586244 7.959250e-01 -0.0148556265
#> beta[1,1]  0.5281054351 0.0928676581  5.6866453 1.295591e-08  0.3460881700
#> beta[2,1] -0.3325010444 0.1012585985 -3.2836821 1.024604e-03 -0.5309642505
#> beta[1,2]  0.0108537124 0.0824571144  0.1316286 8.952781e-01 -0.1507592621
#> beta[2,2]  0.3614197701 0.0896264488  4.0325124 5.518369e-05  0.1857551584
#> psi[1,1]   0.0009432482 0.0001332985  7.0762127 1.481474e-12  0.0006819881
#> psi[2,1]  -0.0002017399 0.0001065954 -1.8925772 5.841411e-02 -0.0004106630
#> psi[2,2]   0.0011560434 0.0001635981  7.0663616 1.590486e-12  0.0008353970
#>                   97.5%
#> mu[1,1]    8.156515e-03
#> mu[2,1]    1.139214e-02
#> beta[1,1]  7.101227e-01
#> beta[2,1] -1.340378e-01
#> beta[1,2]  1.724667e-01
#> beta[2,2]  5.370844e-01
#> psi[1,1]   1.204508e-03
#> psi[2,1]   7.183114e-06
#> psi[2,2]   1.476690e-03
#> 
#> $`4`
#>                     est           se           z            p          2.5%
#> mu[1,1]   -1.309553e-02 0.0032306541 -4.05352143 5.045238e-05 -0.0194274914
#> mu[2,1]    3.261013e-03 0.0061616608  0.52924253 5.966372e-01 -0.0088156203
#> beta[1,1]  1.608442e-01 0.0993298996  1.61929312 1.053842e-01 -0.0338388031
#> beta[2,1] -1.218245e-01 0.1158526136 -1.05154757 2.930072e-01 -0.3488914848
#> beta[1,2] -2.989187e-02 0.0739599364 -0.40416302 6.860928e-01 -0.1748506828
#> beta[2,2]  4.818154e-01 0.0861350109  5.59372356 2.222507e-08  0.3129939207
#> psi[1,1]   7.231707e-04 0.0001022766  7.07073376 1.541166e-12  0.0005227122
#> psi[2,1]   4.352509e-06 0.0000854258  0.05095075 9.593648e-01 -0.0001630790
#> psi[2,2]   1.007466e-03 0.0001425018  7.06984977 1.551015e-12  0.0007281677
#>                   97.5%
#> mu[1,1]   -0.0067635600
#> mu[2,1]    0.0153376462
#> beta[1,1]  0.3555272484
#> beta[2,1]  0.1052424154
#> beta[1,2]  0.1150669406
#> beta[2,2]  0.6506369590
#> psi[1,1]   0.0009236291
#> psi[2,1]   0.0001717840
#> psi[2,2]   0.0012867644
#> 
#> $`5`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0011103680 4.599777e-03 -0.2413961 8.092482e-01 -0.0101257647
#> mu[2,1]    0.0033150458 5.363332e-03  0.6180944 5.365131e-01 -0.0071968927
#> beta[1,1]  0.2990589774 9.596412e-02  3.1163625 1.830970e-03  0.1109727658
#> beta[2,1]  0.0348644291 8.981946e-02  0.3881612 6.978968e-01 -0.1411784844
#> beta[1,2] -0.0801678505 9.682161e-02 -0.8279954 4.076731e-01 -0.2699347206
#> beta[2,2]  0.4658907353 9.043278e-02  5.1517907 2.580109e-07  0.2886457510
#> psi[1,1]   0.0009954764 1.407995e-04  7.0701702 1.547438e-12  0.0007195145
#> psi[2,1]  -0.0001656674 9.403514e-05 -1.7617606 7.810975e-02 -0.0003499729
#> psi[2,2]   0.0008606443 1.217294e-04  7.0701455 1.547713e-12  0.0006220592
#>                  97.5%
#> mu[1,1]   7.905029e-03
#> mu[2,1]   1.382698e-02
#> beta[1,1] 4.871452e-01
#> beta[2,1] 2.109073e-01
#> beta[1,2] 1.095990e-01
#> beta[2,2] 6.431357e-01
#> psi[1,1]  1.271438e-03
#> psi[2,1]  1.863808e-05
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
#> -0.0022590236 -0.0140464491  0.5466784932 -0.0201029609 -0.0487578582 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.2974501650  0.0007904391  0.0001392242  0.0010550295 
#> 
#> $`3`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0019925643 -0.0025230684  0.5281054864 -0.3325010262  0.0108537075 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.3614197820  0.0009432483 -0.0002017400  0.0011560434 
#> 
#> $`4`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -1.089166e-02  9.437629e-05  1.608479e-01 -1.218304e-01 -2.989201e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  4.818154e-01  7.231711e-04  4.354432e-06  1.007466e-03 
#> 
#> $`5`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0005130395  0.0018096495  0.2990566796  0.0348620021 -0.0801683251 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.4658898986  0.0009954749 -0.0001656666  0.0008606358 
#> 
vcov(fit)
#> $`1`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  1.041604e-05  6.394453e-07 -5.053065e-05  1.064716e-06
#> alpha[2,1]  6.394453e-07  9.499932e-06 -2.801566e-06 -4.336125e-05
#> beta[1,1]  -5.053065e-05 -2.801566e-06  8.856853e-03  5.015771e-04
#> beta[2,1]   1.064716e-06 -4.336125e-05  5.015771e-04  8.222883e-03
#> beta[1,2]  -4.233779e-05 -5.315655e-06 -6.328424e-04 -5.455462e-05
#> beta[2,2]  -2.536059e-06 -3.652733e-05 -3.574031e-05 -5.709891e-04
#> psi[1,1]    3.364238e-10  1.976760e-10 -6.474303e-08 -2.604166e-09
#> psi[2,1]    1.039589e-09  9.395534e-10 -1.352695e-08 -4.604865e-08
#> psi[2,2]    2.107367e-10  4.625440e-10 -2.258629e-09  1.264153e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -4.233779e-05 -2.536059e-06  3.364238e-10  1.039589e-09
#> alpha[2,1] -5.315655e-06 -3.652733e-05  1.976760e-10  9.395534e-10
#> beta[1,1]  -6.328424e-04 -3.574031e-05 -6.474303e-08 -1.352695e-08
#> beta[2,1]  -5.455462e-05 -5.709891e-04 -2.604166e-09 -4.604865e-08
#> beta[1,2]   7.838351e-03  4.376544e-04 -2.239131e-09 -4.236162e-08
#> beta[2,2]   4.376544e-04  7.234708e-03  3.354088e-09  1.102995e-08
#> psi[1,1]   -2.239131e-09  3.354088e-09  1.981857e-08  1.237180e-09
#> psi[2,1]   -4.236162e-08  1.102995e-08  1.237180e-09  9.257448e-09
#> psi[2,2]   -6.421594e-09 -1.024542e-07  7.712861e-11  1.150846e-09
#>                 psi[2,2]
#> alpha[1,1]  2.107367e-10
#> alpha[2,1]  4.625440e-10
#> beta[1,1]  -2.258629e-09
#> beta[2,1]   1.264153e-09
#> beta[1,2]  -6.421594e-09
#> beta[2,2]  -1.024542e-07
#> psi[1,1]    7.712861e-11
#> psi[2,1]    1.150846e-09
#> psi[2,2]    1.716567e-08
#> 
#> $`2`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  1.032514e-05  1.895335e-06  4.493444e-06 -4.394636e-07
#> alpha[2,1]  1.895335e-06  1.388421e-05  4.931794e-07  3.218013e-06
#> beta[1,1]   4.493444e-06  4.931794e-07  7.020036e-03  1.240211e-03
#> beta[2,1]  -4.394636e-07  3.218013e-06  1.240211e-03  9.418047e-03
#> beta[1,2]   1.328033e-04  2.597418e-05 -7.460892e-04 -1.525947e-04
#> beta[2,2]   2.323229e-05  1.760397e-04 -1.317536e-04 -9.990952e-04
#> psi[1,1]   -1.460836e-10  2.929628e-10 -8.316573e-08 -4.744438e-09
#> psi[2,1]   -5.795055e-10  6.484645e-10 -1.462846e-09 -2.981591e-08
#> psi[2,2]   -1.337679e-10 -1.334642e-09 -1.844472e-10 -4.715276e-10
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1]  1.328033e-04  2.323229e-05 -1.460836e-10 -5.795055e-10
#> alpha[2,1]  2.597418e-05  1.760397e-04  2.929628e-10  6.484645e-10
#> beta[1,1]  -7.460892e-04 -1.317536e-04 -8.316573e-08 -1.462846e-09
#> beta[2,1]  -1.525947e-04 -9.990952e-04 -4.744438e-09 -2.981591e-08
#> beta[1,2]   6.909494e-03  1.212504e-03 -5.093197e-10 -4.153899e-08
#> beta[2,2]   1.212504e-03  9.204464e-03 -6.262669e-10 -4.278871e-09
#> psi[1,1]   -5.093197e-10 -6.262669e-10  1.249909e-08  2.199596e-09
#> psi[2,1]   -4.153899e-08 -4.278871e-09  2.199596e-09  8.528124e-09
#> psi[2,2]   -4.899661e-09 -6.165283e-08  3.881257e-10  2.938821e-09
#>                 psi[2,2]
#> alpha[1,1] -1.337679e-10
#> alpha[2,1] -1.334642e-09
#> beta[1,1]  -1.844472e-10
#> beta[2,1]  -4.715276e-10
#> beta[1,2]  -4.899661e-09
#> beta[2,2]  -6.165283e-08
#> psi[1,1]    3.881257e-10
#> psi[2,1]    2.938821e-09
#> psi[2,2]    2.226703e-08
#> 
#> $`3`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.428515e-06 -2.010198e-06  3.931428e-05 -8.901848e-06
#> alpha[2,1] -2.010198e-06  1.178478e-05 -1.526394e-05  5.685553e-05
#> beta[1,1]   3.931428e-05 -1.526394e-05  8.624709e-03 -1.819081e-03
#> beta[2,1]  -8.901848e-06  5.685553e-05 -1.819081e-03  1.025325e-02
#> beta[1,2]   2.714043e-05 -1.585734e-05  2.783455e-03 -5.999011e-04
#> beta[2,2]  -6.235683e-06  3.202438e-05 -6.215006e-04  3.312001e-03
#> psi[1,1]   -1.087607e-09  5.405434e-10 -8.827806e-08  6.927073e-08
#> psi[2,1]   -1.891371e-09 -3.578691e-09  1.362891e-07 -6.783630e-08
#> psi[2,2]    1.633134e-09  1.093029e-09 -8.086503e-08  7.041711e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1]  2.714043e-05 -6.235683e-06 -1.087607e-09 -1.891371e-09
#> alpha[2,1] -1.585734e-05  3.202438e-05  5.405434e-10 -3.578691e-09
#> beta[1,1]   2.783455e-03 -6.215006e-04 -8.827806e-08  1.362891e-07
#> beta[2,1]  -5.999011e-04  3.312001e-03  6.927073e-08 -6.783630e-08
#> beta[1,2]   6.799224e-03 -1.494355e-03 -1.230399e-08  2.828585e-08
#> beta[2,2]  -1.494355e-03  8.033098e-03  3.687353e-09  4.355745e-09
#> psi[1,1]   -1.230399e-08  3.687353e-09  1.776847e-08 -3.803155e-09
#> psi[2,1]    2.828585e-08  4.355745e-09 -3.803155e-09  1.136289e-08
#> psi[2,2]   -5.178099e-09 -7.602076e-08  8.297939e-10 -4.702978e-09
#>                 psi[2,2]
#> alpha[1,1]  1.633134e-09
#> alpha[2,1]  1.093029e-09
#> beta[1,1]  -8.086503e-08
#> beta[2,1]   7.041711e-09
#> beta[1,2]  -5.178099e-09
#> beta[2,2]  -7.602076e-08
#> psi[1,1]    8.297939e-10
#> psi[2,1]   -4.702978e-09
#> psi[2,2]    2.676436e-08
#> 
#> $`4`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.037935e-06  5.974619e-08  1.324667e-04 -9.196419e-07
#> alpha[2,1]  5.974619e-08  1.220646e-05  1.226674e-06  1.729195e-04
#> beta[1,1]   1.324667e-04  1.226674e-06  9.866028e-03  3.400859e-05
#> beta[2,1]  -9.196419e-07  1.729195e-04  3.400859e-05  1.342179e-02
#> beta[1,2]  -1.461508e-05  3.633945e-06  2.406514e-04 -2.793440e-05
#> beta[2,2]  -9.033890e-08 -2.074631e-05 -3.704149e-06  3.343181e-04
#> psi[1,1]   -1.128867e-10  5.656405e-10 -1.922137e-08  1.712053e-08
#> psi[2,1]    3.085200e-10 -2.323795e-09  6.579849e-09 -4.783589e-08
#> psi[2,2]   -3.238958e-10 -1.741863e-10 -6.781743e-09  2.555336e-10
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -1.461508e-05 -9.033890e-08 -1.128867e-10  3.085200e-10
#> alpha[2,1]  3.633945e-06 -2.074631e-05  5.656405e-10 -2.323795e-09
#> beta[1,1]   2.406514e-04 -3.704149e-06 -1.922137e-08  6.579849e-09
#> beta[2,1]  -2.793440e-05  3.343181e-04  1.712053e-08 -4.783589e-08
#> beta[1,2]   5.470013e-03  1.497026e-05  1.080062e-08 -6.123695e-08
#> beta[2,2]   1.497026e-05  7.419052e-03 -1.724874e-09  1.862463e-08
#> psi[1,1]    1.080062e-08 -1.724874e-09  1.046051e-08  6.375059e-11
#> psi[2,1]   -6.123695e-08  1.862463e-08  6.375059e-11  7.297322e-09
#> psi[2,2]   -7.487980e-09 -9.158371e-08  1.161757e-12  9.085050e-11
#>                 psi[2,2]
#> alpha[1,1] -3.238958e-10
#> alpha[2,1] -1.741863e-10
#> beta[1,1]  -6.781743e-09
#> beta[2,1]   2.555336e-10
#> beta[1,2]  -7.487980e-09
#> beta[2,2]  -9.158371e-08
#> psi[1,1]    1.161757e-12
#> psi[2,1]    9.085050e-11
#> psi[2,2]    2.030672e-08
#> 
#> $`5`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.968768e-06 -1.649483e-06  3.243268e-06 -5.834085e-06
#> alpha[2,1] -1.649483e-06  8.582767e-06 -5.967519e-07  3.749327e-06
#> beta[1,1]   3.243268e-06 -5.967519e-07  9.209062e-03 -1.527508e-03
#> beta[2,1]  -5.834085e-06  3.749327e-06 -1.527508e-03  8.067549e-03
#> beta[1,2]  -2.883378e-05  4.309788e-06  1.910896e-03 -3.232642e-04
#> beta[2,2]   4.103476e-06 -2.945862e-05 -3.161722e-04  1.665121e-03
#> psi[1,1]   -1.880354e-10 -1.666757e-12 -6.117359e-08  1.071892e-08
#> psi[2,1]   -6.858058e-10 -2.628520e-10  1.323083e-08 -2.498565e-08
#> psi[2,2]    3.083421e-10  3.772055e-10 -6.093995e-10 -7.790843e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -2.883378e-05  4.103476e-06 -1.880354e-10 -6.858058e-10
#> alpha[2,1]  4.309788e-06 -2.945862e-05 -1.666757e-12 -2.628520e-10
#> beta[1,1]   1.910896e-03 -3.161722e-04 -6.117359e-08  1.323083e-08
#> beta[2,1]  -3.232642e-04  1.665121e-03  1.071892e-08 -2.498565e-08
#> beta[1,2]   9.374898e-03 -1.546337e-03 -2.479700e-09 -2.729010e-08
#> beta[2,2]  -1.546337e-03  8.178261e-03  1.560531e-09  1.061952e-08
#> psi[1,1]   -2.479700e-09  1.560531e-09  1.982444e-08 -3.299166e-09
#> psi[2,1]   -2.729010e-08  1.061952e-08 -3.299166e-09  8.842717e-09
#> psi[2,2]    2.274509e-08 -8.226259e-08  5.501844e-10 -2.854363e-09
#>                 psi[2,2]
#> alpha[1,1]  3.083421e-10
#> alpha[2,1]  3.772055e-10
#> beta[1,1]  -6.093995e-10
#> beta[2,1]  -7.790843e-09
#> beta[1,2]   2.274509e-08
#> beta[2,2]  -8.226259e-08
#> psi[1,1]    5.501844e-10
#> psi[2,1]   -2.854363e-09
#> psi[2,2]    1.481769e-08
#> 
converged(fit)
#>    1    2    3    4    5 
#> TRUE TRUE TRUE TRUE TRUE 
confint(fit)
#> $`1`
#>                      est           se          z            p          2.5%
#> alpha[1,1]  3.681113e-03 3.227389e-03  1.1405855 2.540424e-01 -0.0026444527
#> alpha[2,1]  3.388633e-03 3.082196e-03  1.0994218 2.715841e-01 -0.0026523597
#> beta[1,1]   3.316128e-01 9.411085e-02  3.5236400 4.256621e-04  0.1471588903
#> beta[2,1]  -1.976311e-02 9.068011e-02 -0.2179432 8.274734e-01 -0.1974928680
#> beta[1,2]   2.701811e-02 8.853446e-02  0.3051705 7.602363e-01 -0.1465062504
#> beta[2,2]   5.392600e-01 8.505709e-02  6.3399772 2.297991e-10  0.3725511754
#> psi[1,1]    9.953216e-04 1.407785e-04  7.0701276 1.547913e-12  0.0007194009
#> psi[2,1]    6.207966e-05 9.621564e-05  0.6452139 5.187886e-01 -0.0001264995
#> psi[2,2]    9.262859e-04 1.310178e-04  7.0699236 1.550190e-12  0.0006694957
#>                   97.5%
#> alpha[1,1] 0.0100066784
#> alpha[2,1] 0.0094296263
#> beta[1,1]  0.5160666626
#> beta[2,1]  0.1579666420
#> beta[1,2]  0.2005424674
#> beta[2,2]  0.7059688352
#> psi[1,1]   0.0012712423
#> psi[2,1]   0.0002506588
#> psi[2,2]   0.0011830761
#> 
#> $`2`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0022590236 3.213276e-03 -0.7030282 4.820382e-01 -8.556929e-03
#> alpha[2,1] -0.0140464491 3.726152e-03 -3.7696925 1.634488e-04 -2.134957e-02
#> beta[1,1]   0.5466784932 8.378565e-02  6.5247267 6.812562e-11  3.824616e-01
#> beta[2,1]  -0.0201029609 9.704662e-02 -0.2071475 8.358947e-01 -2.103108e-01
#> beta[1,2]  -0.0487578582 8.312337e-02 -0.5865722 5.574910e-01 -2.116767e-01
#> beta[2,2]   0.2974501650 9.593990e-02  3.1003803 1.932723e-03  1.094114e-01
#> psi[1,1]    0.0007904391 1.117993e-04  7.0701583 1.547570e-12  5.713164e-04
#> psi[2,1]    0.0001392242 9.234784e-05  1.5076064 1.316553e-01 -4.177424e-05
#> psi[2,2]    0.0010550295 1.492214e-04  7.0702281 1.546792e-12  7.625608e-04
#>                    97.5%
#> alpha[1,1]  0.0040388814
#> alpha[2,1] -0.0067433245
#> beta[1,1]   0.7108953563
#> beta[2,1]   0.1701049267
#> beta[1,2]   0.1141609470
#> beta[2,2]   0.4854889082
#> psi[1,1]    0.0010095617
#> psi[2,1]    0.0003202226
#> psi[2,2]    0.0013474981
#> 
#> $`3`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0019925643 0.0030705887 -0.6489193 5.163905e-01 -0.0080108076
#> alpha[2,1] -0.0025230684 0.0034328974 -0.7349676 4.623592e-01 -0.0092514237
#> beta[1,1]   0.5281054864 0.0928693108  5.6865447 1.296355e-08  0.3460849820
#> beta[2,1]  -0.3325010262 0.1012583325 -3.2836905 1.024574e-03 -0.5309637110
#> beta[1,2]   0.0108537075 0.0824574061  0.1316280 8.952785e-01 -0.1507598387
#> beta[2,2]   0.3614197820 0.0896275535  4.0324629 5.519534e-05  0.1857530052
#> psi[1,1]    0.0009432483 0.0001332984  7.0762148 1.481452e-12  0.0006819882
#> psi[2,1]   -0.0002017400 0.0001065969 -1.8925506 5.841766e-02 -0.0004106660
#> psi[2,2]    0.0011560434 0.0001635982  7.0663588 1.590519e-12  0.0008353969
#>                    97.5%
#> alpha[1,1]  4.025679e-03
#> alpha[2,1]  4.205287e-03
#> beta[1,1]   7.101260e-01
#> beta[2,1]  -1.340383e-01
#> beta[1,2]   1.724673e-01
#> beta[2,2]   5.370866e-01
#> psi[1,1]    1.204508e-03
#> psi[2,1]    7.186055e-06
#> psi[2,2]    1.476690e-03
#> 
#> $`4`
#>                      est           se           z            p          2.5%
#> alpha[1,1] -1.089166e-02 3.006316e-03 -3.62292643 2.912887e-04 -0.0167839320
#> alpha[2,1]  9.437629e-05 3.493774e-03  0.02701271 9.784496e-01 -0.0067532944
#> beta[1,1]   1.608479e-01 9.932788e-02  1.61936326 1.053691e-01 -0.0338311481
#> beta[2,1]  -1.218304e-01 1.158524e-01 -1.05159947 2.929833e-01 -0.3488969646
#> beta[1,2]  -2.989201e-02 7.395954e-02 -0.40416706 6.860899e-01 -0.1748500416
#> beta[2,2]   4.818154e-01 8.613392e-02  5.59379376 2.221608e-08  0.3129960085
#> psi[1,1]    7.231711e-04 1.022766e-04  7.07073676 1.541132e-12  0.0005227126
#> psi[2,1]    4.354432e-06 8.542436e-05  0.05097413 9.593461e-01 -0.0001630742
#> psi[2,2]    1.007466e-03 1.425016e-04  7.06985232 1.550987e-12  0.0007281675
#>                    97.5%
#> alpha[1,1] -0.0049993904
#> alpha[2,1]  0.0069420470
#> beta[1,1]   0.3555269937
#> beta[2,1]   0.1052362419
#> beta[1,2]   0.1150660233
#> beta[2,2]   0.6506347766
#> psi[1,1]    0.0009236296
#> psi[2,1]    0.0001717831
#> psi[2,2]    0.0012867636
#> 
#> $`5`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0005130395 3.157336e-03 -0.1624913 8.709190e-01 -0.0067013035
#> alpha[2,1]  0.0018096495 2.929636e-03  0.6177045 5.367701e-01 -0.0039323316
#> beta[1,1]   0.2990566796 9.596386e-02  3.1163470 1.831067e-03  0.1109709766
#> beta[2,1]   0.0348620021 8.981954e-02  0.3881338 6.979170e-01 -0.1411810529
#> beta[1,2]  -0.0801683251 9.682406e-02 -0.8279794 4.076822e-01 -0.2699399939
#> beta[2,2]   0.4658898986 9.043374e-02  5.1517266 2.580991e-07  0.2886430273
#> psi[1,1]    0.0009954749 1.407993e-04  7.0701699 1.547442e-12  0.0007195134
#> psi[2,1]   -0.0001656666 9.403572e-05 -1.7617412 7.811303e-02 -0.0003499732
#> psi[2,2]    0.0008606358 1.217279e-04  7.0701599 1.547552e-12  0.0006220535
#>                   97.5%
#> alpha[1,1] 5.675225e-03
#> alpha[2,1] 7.551631e-03
#> beta[1,1]  4.871424e-01
#> beta[2,1]  2.109051e-01
#> beta[1,2]  1.096033e-01
#> beta[2,2]  6.431368e-01
#> psi[1,1]   1.271436e-03
#> psi[2,1]   1.864002e-05
#> psi[2,2]   1.099218e-03
#> 
plot(fit)









# }
```
