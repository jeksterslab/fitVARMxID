# Fit First-Order Vector Autoregressive Models by ID and Save Results

Fits a first-order vector autoregressive model separately for each unit
ID and saves each individual fitted model object to an `.Rds` file. This
function fits the same individual-level models as
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md),
but saves each individual fit to disk. For each unique value of `id`,
the model is fit using the corresponding subset of `data`. The fitted
object for that ID is saved to `path` with file name `prefix_id.Rds`,
where `id` is replaced by the unit ID value. The value added by
`FitVARMxIDSave()` is that the individual fits are persisted to disk
while the function still returns a collated object of class `varmxid`,
similar to the object returned by
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).

## Usage

``` r
FitVARMxIDSave(
  data,
  observed,
  id,
  time = NULL,
  ct = FALSE,
  center = TRUE,
  path = getwd(),
  prefix = "fitvarmx",
  overwrite = TRUE,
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
  variable), and at least one column of observed values. The rows of
  each `id` must be in time order. In discrete time, consecutive rows
  are one time step apart: keep a missed occasion as a row with `NA`.
  The output has the ids in sorted order (`sort(unique(id))`).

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

- path:

  Character string. Path to the directory where the individual fitted
  model objects are saved. The directory must already exist.

- prefix:

  Character string. Prefix used for the saved file names. Files are
  saved as `prefix_id.Rds`, so an `id` cannot contain `/` or a
  backslash.

- overwrite:

  Logical. If `TRUE`, existing saved fitted model objects from a
  previous run are overwritten. If `FALSE`, existing files are left
  unchanged and are read from disk instead; the call stops when a file
  is from other data or arguments (other than `ncores` and `silent`) or
  from an earlier version.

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
  `id`, in the order of the sorted ids. Fixed elements are used exactly
  as given. Fixed `effects` that are not stable are an error with
  `initial = "stationary"` (the default) or `stable = TRUE`; free
  starting values are moved to a stable matrix. A block left out starts
  from the data (`start = "data"`) or from the defaults: zero for the
  mean blocks, a diagonal `effects` matrix with 0.001 (DT) or -0.1 (CT),
  and identity covariance matrices (an `effects` block fixed as a whole
  without a value is zero; to fix single elements, give their values
  here).

- lbound, ubound:

  Named lists by block. Lower and upper bounds of the free elements. For
  `effects`, the defaults are `-2.5` and `2.5` in DT; in CT, no lower
  bound and an upper bound of `-1e-10` on the diagonal. For the
  covariance blocks, the bounds apply to the variances only (a vector,
  or a matrix with `NA` off the diagonal); they must be positive. They
  are exact for a diagonal block. For a symmetric block they apply to
  the diagonal of \\(\boldsymbol{D}\\) in \\(\boldsymbol{L}
  \boldsymbol{D} \boldsymbol{L}^{\prime}\\), the variance of each
  variable given the variables before it, not to the variance itself:
  with \\(\boldsymbol{D}\\) an identity matrix and \\(L\_{2, 1} = 1\\),
  the variances are 1 and 2. The fit never moves a bound given here: an
  `id` whose estimate is at such a bound did not converge
  (`reason = "bounds"`), except for a variance at its lower bound.
  `method = "ols"` takes no bounds.

- equal:

  Named list by block. `equal$noise = TRUE` (or `error`, `init_cov`)
  constrains the free variances of the block to be equal, estimated as a
  single shared parameter. In a symmetric block, the elements of
  \\(\boldsymbol{D}\\) are equal (see `lbound`), not the variances; use
  a diagonal block for equal variances.

- stable:

  Logical. If `TRUE`, every trial value of `effects` is stable (in
  discrete time, the eigenvalues of the transition matrix are inside the
  unit circle; in continuous time, the eigenvalues of the drift matrix
  have negative real parts), so the estimates are stable too. `effects`
  is then a function of other parameters: with every element free, the
  reparameterization of Ansley and Kohn (1986; discrete time) or the
  Lyapunov form \\((-\boldsymbol{\Psi} / 2 + \boldsymbol{M})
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
  `error = "none"`, `initial = "stationary"` or `"diffuse"` (neither is
  used), a fixed `obs_intercept`, `setpoint` or `intercept` free or
  fixed as a whole, free or fixed elements of `effects`, and a free
  `noise` (full or diagonal); other options stop with an error. The
  sampling covariance matrix is the inverse of the conditional
  information matrix (the delta method for `setpoint`); with
  `se = "small"`, the small-sample (HC3-type) sandwich. An `id` is
  reported as not converged when it has fewer than \\(k + 2\\) pairs of
  complete rows, when `noise` is singular, or when the generalized least
  squares iterations do not settle. An `effects` estimate that is not
  stable is reported with a warning. The -2 log-likelihood (`-2LL`) is
  conditional and not comparable with that of `method = "ml"`.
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
  rescue passes cannot widen (a bound from `lbound` or `ubound`, for
  example), its gradient points out of the admissible region, and the
  gradient of every other parameter is below `1e-2`. With `ct = TRUE`,
  this is typically a drift diagonal at its upper bound (`-1e-10`): the
  data look non-stationary. Such an `id` is reported as not converged
  (`fitting$boundary` is `TRUE`); its estimates are the constrained
  maximum, and its standard errors are not valid. If `"default"`, every
  `id` starts from the same default values (see `values`) and the fit
  starts with
  [`OpenMx::mxTryHard()`](https://rdrr.io/pkg/OpenMx/man/mxTryHard.html),
  as in fitVARMxID 1.0.6 and earlier. Values given in `values` are never
  replaced.

- se:

  Character string. The sampling covariance matrix the methods use by
  default. `"model"` (the default): the inverse of the information
  matrix. `"small"`: for discrete-time models without measurement error,
  with `effects` and the `setpoint` (or `intercept`) free, the
  small-sample (HC3-type; MacKinnon and White, 1985) sandwich of the
  `intercept`/`setpoint` and `effects` blocks from the least squares
  regression of \\(\boldsymbol{y}\_{t}\\) on \\(\boldsymbol{y}\_{t -
  1}\\) (the delta method for the `setpoint`); the other blocks use
  `"model"`. For an `id` with fewer than \\(k + 2\\) pairs of complete
  rows, or with a pair that alone determines an estimate (leverage 1),
  these standard errors are `NA`, with one warning per call
  (`converged(fit, details = TRUE)$se_small`). In a simulation (2026;
  \\(k\\) = 2 and 3, \\(T\\) from 20 to 150), the model-based standard
  errors of `effects` were too small for short series (about .81 to .88
  of the empirical standard deviation at \\(T = 20\\)), and the HC3-type
  ones were close (.98 to 1.08; Wald coverage .91 to .95).

- bias_correct:

  Logical. If `TRUE`, [`coef()`](https://rdrr.io/r/stats/coef.html)
  returns `effects` corrected for the small-sample bias of the least
  squares estimate (Nicholls and Pope, 1988; Pope, 1990), evaluated at
  the least squares estimate. For the same models as `se = "small"`,
  which pairs with it. The correction is `NA` for an `id` whose
  estimate, or corrected estimate, is not stable
  (`converged(fit, details = TRUE)$bias_corrected`). In the simulation
  above, the correction removed 50 to 100 percent of the bias at little
  cost in variance. With `se = "small"`, the standard errors of
  `effects` are those of the corrected estimate, slightly larger (for
  one variable, by \\(3 / T\\)): in a simulation (2026; \\(k\\) = 2 and
  3, \\(T\\) from 20 to 150), they brought the Wald coverage closer to
  .95. With `se = "model"`, they are those of the uncorrected estimate.
  Default: `FALSE`.

- control:

  List. Fitting options from
  [`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)
  (`seed`, `tries_explore`, `tries_local`, `max_attempts`, `rescue`,
  `silent`, `ncores`).

- ...:

  Not used: any argument here is an error. For an argument of fitVARMxID
  1.0 (`beta_free`, `psi_diag`, `psi_d_values`, `robust`, `seed`, ...),
  removed in 1.1.0, the error names its replacement.

## Value

Returns an object of class `varmxid`, with the same general structure as
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).
The object collates the individual saved fits and contains:

- call:

  Function call.

- args:

  List of function arguments, including `path`, `prefix`, and
  `overwrite`.

- fun:

  Function used (`"FitVARMxIDSave"`).

- model:

  A list of generated OpenMx models.

- output:

  A list of fitted OpenMx models.

- converged:

  A named logical vector indicating converged cases.

- se:

  The `se` of the fit, the default of the methods.

- fitting:

  A data frame with one row per `id`: the fitting pass that ended the
  fit (`step`), the test that accepted it (`criterion`), whether it
  ended at a boundary solution (`boundary`), and the time in seconds
  (`seconds`); see
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).

- diagnostics:

  A data frame with one row per `id`; see
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
  and
  [`converged()`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md).

In addition, each individual fit is saved to disk as an `.Rds` file. If
a model fails for a given ID, an error object is saved as
`prefix_id_error.Rds`, and that ID is omitted from the returned collated
`varmxid` object.

## Details

Each `id` is fitted alone, so the rescue from the estimates of the other
ids (`rescue` in
[`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md))
is not available.

## References

Hunter, M. D. (2018). State space modeling in an open source, modular,
structural equation modeling environment. *Structural Equation Modeling:
A Multidisciplinary Journal*, *25*(2), 307-324.
[doi:10.1080/10705511.2017.1369354](https://doi.org/10.1080/10705511.2017.1369354)

Neale, M. C., Hunter, M. D., Pritikin, J. N., Zahery, M., Brick, T. R.,
Kirkpatrick, R. M., Estabrook, R., Bates, T. C., Maes, H. H., & Boker,
S. M. (2016). OpenMx 2.0: Extended structural equation and statistical
modeling. *Psychometrika*, *81*(2), 535-549.
[doi:10.1007/s11336-014-9435-8](https://doi.org/10.1007/s11336-014-9435-8)

## See also

Other VAR Functions:
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md),
[`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md),
[`LDL()`](https://jeksterslab.github.io/fitVARMxID/reference/LDL.md),
[`Parameters()`](https://jeksterslab.github.io/fitVARMxID/reference/Parameters.md),
[`Refit()`](https://jeksterslab.github.io/fitVARMxID/reference/Refit.md),
[`Softplus()`](https://jeksterslab.github.io/fitVARMxID/reference/Softplus.md)

## Examples

``` r
# \donttest{
# Generate data using the simStateSpace package ----------------------
set.seed(42)
n <- 5
time <- 100
p <- 2
alpha <- rep(x = 0, times = p)
beta <- 0.50 * diag(p)
psi <- 0.001 * diag(p)
psi_l <- t(chol(psi))
mu0 <- simStateSpace::SSMMeanEta(
  beta = beta,
  alpha = alpha
)
sigma0 <- simStateSpace::SSMCovEta(
  beta = beta,
  psi = psi
)
sigma0_l <- t(chol(sigma0))
sim <- simStateSpace::SimSSMVARFixed(
  n = n,
  time = time,
  mu0 = mu0,
  sigma0_l = sigma0_l,
  alpha = alpha,
  beta = beta,
  psi_l = psi_l
)
data <- as.data.frame(sim)

# Save results to a temporary directory ------------------------------
path <- tempdir()

# Fit the model with person-mean centering ---------------------------
fit <- FitVARMxIDSave(
  data = data,
  observed = paste0("y", seq_len(p)),
  id = "id",
  center = TRUE,
  path = path,
  prefix = "fitvarmx_centered"
)
#> 
#> See /tmp/RtmphqvPoi for the saved results.
print(fit)
#> Call:
#> FitVARMxIDSave(data = data, observed = paste0("y", seq_len(p)), 
#>     id = "id", center = TRUE, path = path, prefix = "fitvarmx_centered")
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
#> FitVARMxIDSave(data = data, observed = paste0("y", seq_len(p)), 
#>     id = "id", center = TRUE, path = path, prefix = "fitvarmx_centered")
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
#>  0.2974501641  0.0007904391  0.0001392242  0.0010550294 
#> 
#> $`3`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0042622834 -0.0017317444  0.5281054349 -0.3325010442  0.0108537123 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.3614197702  0.0009432482 -0.0002017399  0.0011560434 
#> 
#> $`4`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -1.309553e-02  3.261013e-03  1.608442e-01 -1.218245e-01 -2.989187e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  4.818154e-01  7.231707e-04  4.352509e-06  1.007466e-03 
#> 
#> $`5`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0011103680  0.0033150458  0.2990589776  0.0348644295 -0.0801678503 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.4658907356  0.0009954764 -0.0001656674  0.0008606443 
#> 
vcov(fit)
#> $`1`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    2.224532e-05  2.743978e-06 -5.546255e-06  5.372262e-06  1.426044e-05
#> mu[2,1]    2.743978e-06  4.246264e-05 -8.597238e-08  2.688376e-07 -6.085783e-06
#> beta[1,1] -5.546255e-06 -8.597238e-08  8.856829e-03  5.016226e-04 -6.328810e-04
#> beta[2,1]  5.372262e-06  2.688376e-07  5.016226e-04  8.222976e-03 -5.460700e-05
#> beta[1,2]  1.426044e-05 -6.085783e-06 -6.328810e-04 -5.460700e-05  7.838473e-03
#> beta[2,2]  1.561417e-06  2.505689e-05 -3.585433e-05 -5.711767e-04  4.374939e-04
#> psi[1,1]  -6.352837e-11  4.506895e-10 -6.470747e-08 -2.599339e-09 -2.269061e-09
#> psi[2,1]   1.052111e-09  1.585311e-09 -1.344954e-08 -4.601781e-08 -4.237818e-08
#> psi[2,2]   2.045105e-10 -5.690354e-10 -2.213629e-09  1.290043e-09 -6.457618e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]    1.561417e-06 -6.352837e-11  1.052111e-09  2.045105e-10
#> mu[2,1]    2.505689e-05  4.506895e-10  1.585311e-09 -5.690354e-10
#> beta[1,1] -3.585433e-05 -6.470747e-08 -1.344954e-08 -2.213629e-09
#> beta[2,1] -5.711767e-04 -2.599339e-09 -4.601781e-08  1.290043e-09
#> beta[1,2]  4.374939e-04 -2.269061e-09 -4.237818e-08 -6.457618e-09
#> beta[2,2]  7.234890e-03  3.311905e-09  1.103711e-08 -1.024723e-07
#> psi[1,1]   3.311905e-09  1.981857e-08  1.237245e-09  7.716143e-11
#> psi[2,1]   1.103711e-08  1.237245e-09  9.257246e-09  1.150914e-09
#> psi[2,2]  -1.024723e-07  7.716143e-11  1.150914e-09  1.716566e-08
#> 
#> $`2`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    3.711419e-05  1.027997e-06 -1.261097e-06 -1.486564e-06 -6.233832e-06
#> mu[2,1]    1.027997e-06  2.111878e-05 -5.441472e-07 -5.153028e-06  3.401094e-06
#> beta[1,1] -1.261097e-06 -5.441472e-07  7.020160e-03  1.240256e-03 -7.462438e-04
#> beta[2,1] -1.486564e-06 -5.153028e-06  1.240256e-03  9.418386e-03 -1.528442e-04
#> beta[1,2] -6.233832e-06  3.401094e-06 -7.462438e-04 -1.528442e-04  6.909722e-03
#> beta[2,2] -5.121767e-07 -6.252372e-06 -1.318085e-04 -9.992959e-04  1.212499e-03
#> psi[1,1]   1.730593e-10  4.489126e-10 -8.318409e-08 -4.759716e-09 -5.442114e-10
#> psi[2,1]   4.312882e-10  1.152270e-09 -1.542643e-09 -3.006160e-08 -4.177019e-08
#> psi[2,2]  -6.283067e-11 -1.487382e-10 -2.309361e-10 -5.640718e-10 -4.990884e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -5.121767e-07  1.730593e-10  4.312882e-10 -6.283067e-11
#> mu[2,1]   -6.252372e-06  4.489126e-10  1.152270e-09 -1.487382e-10
#> beta[1,1] -1.318085e-04 -8.318409e-08 -1.542643e-09 -2.309361e-10
#> beta[2,1] -9.992959e-04 -4.759716e-09 -3.006160e-08 -5.640718e-10
#> beta[1,2]  1.212499e-03 -5.442114e-10 -4.177019e-08 -4.990884e-09
#> beta[2,2]  9.204675e-03 -6.676219e-10 -4.393124e-09 -6.171609e-08
#> psi[1,1]  -6.676219e-10  1.249911e-08  2.199561e-09  3.881019e-10
#> psi[2,1]  -4.393124e-09  2.199561e-09  8.528494e-09  2.938913e-09
#> psi[2,2]  -6.171609e-08  3.881019e-10  2.938913e-09  2.226707e-08
#> 
#> $`3`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    4.014791e-05 -2.654771e-05 -4.975625e-06  3.475470e-08  6.951733e-06
#> mu[2,1]   -2.654771e-05  4.483616e-05 -7.484598e-06  1.159744e-05 -2.039440e-05
#> beta[1,1] -4.975625e-06 -7.484598e-06  8.624543e-03 -1.818945e-03  2.783359e-03
#> beta[2,1]  3.475470e-08  1.159744e-05 -1.818945e-03  1.025304e-02 -5.998133e-04
#> beta[1,2]  6.951733e-06 -2.039440e-05  2.783359e-03 -5.998133e-04  6.799070e-03
#> beta[2,2] -1.949051e-06  7.272733e-06 -6.214275e-04  3.312017e-03 -1.494257e-03
#> psi[1,1]  -1.435934e-09  1.121643e-09 -8.826189e-08  6.929777e-08 -1.226499e-08
#> psi[2,1]  -5.396723e-09 -2.352541e-09  1.363729e-07 -6.765507e-08  2.840566e-08
#> psi[2,2]   4.202743e-09 -3.177502e-10 -8.094416e-08  6.963145e-09 -5.265890e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -1.949051e-06 -1.435934e-09 -5.396723e-09  4.202743e-09
#> mu[2,1]    7.272733e-06  1.121643e-09 -2.352541e-09 -3.177502e-10
#> beta[1,1] -6.214275e-04 -8.826189e-08  1.363729e-07 -8.094416e-08
#> beta[2,1]  3.312017e-03  6.929777e-08 -6.765507e-08  6.963145e-09
#> beta[1,2] -1.494257e-03 -1.226499e-08  2.840566e-08 -5.265890e-09
#> beta[2,2]  8.032976e-03  3.710319e-09  4.544965e-09 -7.607333e-08
#> psi[1,1]   3.710319e-09  1.776845e-08 -3.803107e-09  8.297791e-10
#> psi[2,1]   4.544965e-09 -3.803107e-09  1.136244e-08 -4.702798e-09
#> psi[2,2]  -7.607333e-08  8.297791e-10 -4.702798e-09  2.676431e-08
#> 
#> $`4`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    1.043713e-05 -3.604407e-06  4.814483e-06 -1.627806e-06 -1.950334e-07
#> mu[2,1]   -3.604407e-06  3.796606e-05  3.521746e-07 -3.004570e-06  7.858688e-06
#> beta[1,1]  4.814483e-06  3.521746e-07  9.865937e-03  3.418345e-05  2.406001e-04
#> beta[2,1] -1.627806e-06 -3.004570e-06  3.418345e-05  1.342143e-02 -2.775422e-05
#> beta[1,2] -1.950334e-07  7.858688e-06  2.406001e-04 -2.775422e-05  5.469967e-03
#> beta[2,2]  7.301106e-08 -1.813228e-06 -3.518367e-06  3.344289e-04  1.495985e-05
#> psi[1,1]   1.859203e-10  6.042866e-10 -1.927755e-08  1.714159e-08  1.079609e-08
#> psi[2,1]   1.407528e-10 -3.191363e-09  6.775216e-09 -4.763079e-08 -6.118024e-08
#> psi[2,2]  -2.788237e-10 -8.534546e-10 -6.773523e-09  3.717361e-10 -7.500271e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]    7.301106e-08  1.859203e-10  1.407528e-10 -2.788237e-10
#> mu[2,1]   -1.813228e-06  6.042866e-10 -3.191363e-09 -8.534546e-10
#> beta[1,1] -3.518367e-06 -1.927755e-08  6.775216e-09 -6.773523e-09
#> beta[2,1]  3.344289e-04  1.714159e-08 -4.763079e-08  3.717361e-10
#> beta[1,2]  1.495985e-05  1.079609e-08 -6.118024e-08 -7.500271e-09
#> beta[2,2]  7.419051e-03 -1.701851e-09  1.858642e-08 -9.163028e-08
#> psi[1,1]  -1.701851e-09  1.046049e-08  6.375945e-11  1.159750e-12
#> psi[2,1]   1.858642e-08  6.375945e-11  7.297128e-09  9.075195e-11
#> psi[2,2]  -9.163028e-08  1.159750e-12  9.075195e-11  2.030675e-08
#> 
#> $`5`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    2.115795e-05 -6.312471e-06 -9.190924e-07 -7.449637e-06  2.699167e-07
#> mu[2,1]   -6.312471e-06  2.876534e-05  3.527606e-08  9.705393e-08 -8.259431e-07
#> beta[1,1] -9.190924e-07  3.527606e-08  9.208967e-03 -1.527457e-03  1.910785e-03
#> beta[2,1] -7.449637e-06  9.705393e-08 -1.527457e-03  8.067526e-03 -3.231555e-04
#> beta[1,2]  2.699167e-07 -8.259431e-07  1.910785e-03 -3.231555e-04  9.374553e-03
#> beta[2,2] -5.868333e-08 -7.868712e-06 -3.160665e-04  1.665075e-03 -1.546101e-03
#> psi[1,1]  -1.656920e-10 -2.962800e-11 -6.108820e-08  1.076466e-08 -2.394106e-09
#> psi[2,1]  -1.084744e-09 -4.360799e-10  1.338459e-08 -2.490565e-08 -2.717000e-08
#> psi[2,2]   5.231742e-10  2.351079e-10 -6.498160e-10 -7.737604e-09  2.271935e-08
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -5.868333e-08 -1.656920e-10 -1.084744e-09  5.231742e-10
#> mu[2,1]   -7.868712e-06 -2.962800e-11 -4.360799e-10  2.351079e-10
#> beta[1,1] -3.160665e-04 -6.108820e-08  1.338459e-08 -6.498160e-10
#> beta[2,1]  1.665075e-03  1.076466e-08 -2.490565e-08 -7.737604e-09
#> beta[1,2] -1.546101e-03 -2.394106e-09 -2.717000e-08  2.271935e-08
#> beta[2,2]  8.178095e-03  1.646496e-09  1.075541e-08 -8.224254e-08
#> psi[1,1]   1.646496e-09  1.982450e-08 -3.299143e-09  5.501789e-10
#> psi[2,1]   1.075541e-08 -3.299143e-09  8.842632e-09 -2.854322e-09
#> psi[2,2]  -8.224254e-08  5.501789e-10 -2.854322e-09  1.481806e-08
#> 
converged(fit)
#>    1    2    3    4    5 
#> TRUE TRUE TRUE TRUE TRUE 
confint(fit)
#> $`1`
#>                     est           se          z            p          2.5%
#> mu[1,1]    5.794708e-03 4.716494e-03  1.2286050 2.192200e-01 -0.0034494507
#> mu[2,1]    7.106203e-03 6.516337e-03  1.0905211 2.754837e-01 -0.0056655827
#> beta[1,1]  3.316128e-01 9.411073e-02  3.5236448 4.256545e-04  0.1471591378
#> beta[2,1] -1.976311e-02 9.068063e-02 -0.2179420 8.274743e-01 -0.1974938773
#> beta[1,2]  2.701811e-02 8.853515e-02  0.3051682 7.602381e-01 -0.1465075953
#> beta[2,2]  5.392600e-01 8.505816e-02  6.3398976 2.299180e-10  0.3725490804
#> psi[1,1]   9.953216e-04 1.407784e-04  7.0701288 1.547899e-12  0.0007194010
#> psi[2,1]   6.207966e-05 9.621458e-05  0.6452209 5.187840e-01 -0.0001264975
#> psi[2,2]   9.262859e-04 1.310178e-04  7.0699239 1.550186e-12  0.0006694957
#>                  97.5%
#> mu[1,1]   0.0150388673
#> mu[2,1]   0.0198779880
#> beta[1,1] 0.5160664150
#> beta[2,1] 0.1579676508
#> beta[1,2] 0.2005438120
#> beta[2,2] 0.7059709301
#> psi[1,1]  0.0012712423
#> psi[2,1]  0.0002506568
#> psi[2,2]  0.0011830761
#> 
#> $`2`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0028415738 6.092141e-03 -0.4664327 6.409058e-01 -1.478195e-02
#> mu[2,1]   -0.0199122172 4.595517e-03 -4.3329652 1.471144e-05 -2.891927e-02
#> beta[1,1]  0.5466784932 8.378640e-02  6.5246690 6.815187e-11  3.824602e-01
#> beta[2,1] -0.0201029611 9.704837e-02 -0.2071437 8.358976e-01 -2.103143e-01
#> beta[1,2] -0.0487578579 8.312474e-02 -0.5865625 5.574975e-01 -2.116793e-01
#> beta[2,2]  0.2974501641 9.594100e-02  3.1003448 1.932955e-03  1.094093e-01
#> psi[1,1]   0.0007904391 1.117994e-04  7.0701547 1.547611e-12  5.713163e-04
#> psi[2,1]   0.0001392242 9.234984e-05  1.5075737 1.316637e-01 -4.177817e-05
#> psi[2,2]   0.0010550294 1.492216e-04  7.0702216 1.546865e-12  7.625606e-04
#>                   97.5%
#> mu[1,1]    0.0090988038
#> mu[2,1]   -0.0109051685
#> beta[1,1]  0.7108968099
#> beta[2,1]  0.1701083449
#> beta[1,2]  0.1141636336
#> beta[2,2]  0.4854910604
#> psi[1,1]   0.0010095619
#> psi[2,1]   0.0003202266
#> psi[2,2]   0.0013474983
#> 
#> $`3`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0042622834 0.0063362377 -0.6726836 5.011486e-01 -0.0166810810
#> mu[2,1]   -0.0017317444 0.0066959808 -0.2586244 7.959250e-01 -0.0148556257
#> beta[1,1]  0.5281054349 0.0928684156  5.6865990 1.295943e-08  0.3460866850
#> beta[2,1] -0.3325010442 0.1012572796 -3.2837248 1.024449e-03 -0.5309616654
#> beta[1,2]  0.0108537123 0.0824564704  0.1316296 8.952773e-01 -0.1507579999
#> beta[2,2]  0.3614197702 0.0896268723  4.0324934 5.518817e-05  0.1857543286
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
#> psi[2,1]   7.181964e-06
#> psi[2,2]   1.476690e-03
#> 
#> $`4`
#>                     est           se           z            p          2.5%
#> mu[1,1]   -1.309553e-02 3.230654e-03 -4.05352145 5.045237e-05 -0.0194274914
#> mu[2,1]    3.261013e-03 6.161660e-03  0.52924258 5.966372e-01 -0.0088156191
#> beta[1,1]  1.608442e-01 9.932742e-02  1.61933349 1.053755e-01 -0.0338339493
#> beta[2,1] -1.218245e-01 1.158509e-01 -1.05156303 2.930001e-01 -0.3488881478
#> beta[1,2] -2.989187e-02 7.395923e-02 -0.40416690 6.860900e-01 -0.1748492924
#> beta[2,2]  4.818154e-01 8.613391e-02  5.59379500 2.221593e-08  0.3129960767
#> psi[1,1]   7.231707e-04 1.022765e-04  7.07074015 1.541095e-12  0.0005227124
#> psi[2,1]   4.352509e-06 8.542323e-05  0.05095229 9.593635e-01 -0.0001630739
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
#> beta[1,1]  0.2990589776 9.596337e-02  3.1163869 1.830819e-03  0.1109742379
#> beta[2,1]  0.0348644295 8.981941e-02  0.3881614 6.978966e-01 -0.1411783743
#> beta[1,2] -0.0801678503 9.682228e-02 -0.8279897 4.076763e-01 -0.2699360252
#> beta[2,2]  0.4658907356 9.043282e-02  5.1517883 2.580142e-07  0.2886456694
#> psi[1,1]   0.0009954764 1.407995e-04  7.0701695 1.547446e-12  0.0007195144
#> psi[2,1]  -0.0001656674 9.403527e-05 -1.7617582 7.811016e-02 -0.0003499732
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









# }
```
