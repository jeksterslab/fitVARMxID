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
  initial = c("stationary", "diffuse", "values"),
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
  is from other data or arguments (other than `ncores` and `silent`),
  from another version of fitVARMxID or OpenMx, with another optimizer,
  or from an earlier version of the file. The standard errors (`se`) and
  the bias correction (`bias_correct`) are computed again from the saved
  fit.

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
  `"diffuse"`: a zero mean and a diagonal covariance matrix with 1000
  times the variance of each observed variable within the `id`: wide
  enough not to inform the fit, in any units of the data, and not
  implied by the process (estimates outside the stationary region are
  then possible). `"values"`: fixed at `values$init_mean` (zero if
  `NULL`) and `values$init_cov`. The initial condition is an assumption,
  not an estimate: an `id` has one series, hence one first observation,
  which does not identify an initial mean and covariance matrix. They
  cannot be estimated (`initial = "free"` of earlier versions is an
  error), and `init_mean` and `init_cov` are blocks of `values` only.

- free:

  Named list by block. Which elements of each block are estimated. The
  blocks are `setpoint` (\\(\boldsymbol{\mu}\\), with `center = TRUE`),
  `intercept` (\\(\boldsymbol{\alpha}\\), with `center = FALSE`),
  `effects` (\\(\boldsymbol{\beta}\\): the autoregressive and
  cross-lagged effects in DT, the drift matrix in CT), `noise`
  (\\(\boldsymbol{\Psi}\\)), `obs_intercept` (\\(\boldsymbol{\nu}\\)),
  and `error` (\\(\boldsymbol{\Theta}\\)); see the notation table in
  Details. The initial condition (`init_mean`,
  \\(\boldsymbol{\mu}\_{0}\\), and `init_cov`,
  \\(\boldsymbol{\Sigma}\_{0}\\)) is never estimated: see `initial`.
  Each element is `TRUE` or `FALSE` for the whole block, or a logical
  vector or matrix of the block's shape. `FALSE` fixes the block (or the
  element) at `values`. A block left out keeps its default: `setpoint`,
  `intercept`, `effects`, and `noise` are estimated, `obs_intercept` is
  fixed at zero, and `error` follows the argument `error`. For the
  covariance blocks (`noise`, `error`), `free` is a symmetric logical
  matrix: the diagonal frees the variances and the lower triangle the
  elements of the LDL factor. All free, diagonal, and all fixed are
  exact. A fixed off-diagonal element fixes the element of the LDL
  factor (at its value in `values`), not the covariance, unless the
  earlier variables are uncorrelated.

- values:

  Named list by block. Starting values of the free elements and values
  of the fixed elements. Mean blocks are vectors and `effects` is a
  matrix. With `initial = "values"`, `init_mean` and `init_cov` are the
  fixed initial mean and covariance matrix. Covariance blocks are
  covariance matrices (symmetric and positive definite). Each element
  can also be a list with one value per `id`, in the order of the sorted
  ids. Fixed elements are used exactly as given. Fixed `effects` that
  are not stable are an error with `initial = "stationary"` (the
  default) or `stable = TRUE`; free starting values are moved to a
  stable matrix. A block left out starts from the data
  (`start = "data"`) or from the defaults: zero for the mean blocks, a
  diagonal `effects` matrix with 0.001 (DT) or -0.1 (CT), and identity
  covariance matrices (an `effects` block fixed as a whole without a
  value is zero; to fix single elements, give their values here: an
  element of the diagonal of `effects` fixed without a value is an
  error). With `noise = "diag"` or `error = "diag"`, covariances in a
  block with fixed variances are an error, and those in starting values
  are ignored.

- lbound, ubound:

  Named lists by block. Lower and upper bounds of the free elements.
  Bounds given here are in the units of the data. For `effects`, the
  defaults are `-2.5` and `2.5` in DT; in CT, no lower bound and an
  upper bound of `-1e-10` on the diagonal. These defaults apply in the
  units the `id` is fitted in (see the section Units): by default, to
  the effects between variables in standard deviation units (in CT, per
  median time interval). For the covariance blocks, the bounds apply to
  the variances only (a vector, or a matrix with `NA` off the diagonal).
  The default upper bound of a variance is about 100 times the variance
  of its variable within the `id` (the standard deviation is rounded to
  a power of 2; for `noise` in CT, per median time interval), with
  `scale = TRUE` and with `scale = FALSE`. A bound of a variance must be
  greater than `1e-8` in the units the `id` is fitted in, since a free
  variance is always above it: with `scale = TRUE`, a lower bound at or
  below it is dropped, and an upper bound must be between `1e-8` and
  `700` there (the message gives the limit in the units of the data).
  They are exact for a diagonal block. For a symmetric block they apply
  to the diagonal of \\(\boldsymbol{D}\\) in \\(\boldsymbol{L}
  \boldsymbol{D} \boldsymbol{L}^{\prime}\\), the variance of each
  variable given the variables before it, not to the variance itself:
  with \\(\boldsymbol{D}\\) an identity matrix and \\(L\_{2, 1} = 1\\),
  the variances are 1 and 2. The fit never moves a bound given here: an
  `id` whose estimate is at such a bound did not converge
  (`reason = "bounds"`), except for a variance at its lower bound.
  `method = "ols"` takes no bounds.

- equal:

  Named list by block. `equal$noise = TRUE` (or `error`) constrains the
  free variances of the block to be equal, estimated as a single shared
  parameter. In a symmetric block, the elements of \\(\boldsymbol{D}\\)
  are equal (see `lbound`), not the variances; use a diagonal block for
  equal variances.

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
  `"model"`, and the covariances between these estimates and those of
  `noise`, close to zero in the model-based matrix, are set to zero. For
  an `id` with fewer than \\(k + 2\\) pairs of complete rows, or with a
  pair that alone determines an estimate (leverage 1), these standard
  errors are `NA`, with one warning per call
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
  .95. This derivative holds `noise` fixed at its estimate: an
  approximation for more than one variable, since the correction also
  depends on `noise`, which is estimated from the same data (for one
  variable, `noise` cancels). With `method = "ml"`, the correction is
  that of the least squares estimate, applied to the maximum likelihood
  estimate. The coverage above includes these approximations. With
  `se = "model"`, they are those of the uncorrected estimate. Default:
  `FALSE`.

- control:

  List. Fitting options from
  [`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)
  (`seed`, `tries_explore`, `tries_local`, `max_attempts`, `rescue`,
  `silent`, `ncores`, `scale`).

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

  A list of fitted OpenMx models (with `method = "ols"`, lists with the
  estimates).

- converged:

  A named logical vector indicating converged cases.

- se:

  The `se` of the fit, the default of the methods.

- bias_correct:

  The `bias_correct` of the fit.

- small:

  With `se = "small"`, the list of small-sample sampling covariance
  matrices of the converged ids.

- bias:

  With `bias_correct = TRUE`, the list of bias matrices of `effects` of
  the converged ids.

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

- scale:

  The units each `id` was fitted in; see the section Units of
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).

In addition, each individual fit is saved to disk as an `.Rds` file. If
the fit of an ID stops with an error, the error is saved as `id.Rds` in
the folder `prefix_error` of `path`, and that ID stays in the returned
object as not converged (`reason` `"error"` in
[`converged()`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)
with `details = TRUE`), as in
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).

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

# Fit the model with the set point of each person --------------------
fit <- FitVARMxIDSave(
  data = data,
  observed = paste0("y", seq_len(p)),
  id = "id",
  center = TRUE,
  path = path,
  prefix = "fitvarmx_centered"
)
#> 
#> See /tmp/RtmpJseCMZ for the saved results.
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
#> -0.0028415736 -0.0199122174  0.5466784873 -0.0201029591 -0.0487578565 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.2974501649  0.0007904391  0.0001392242  0.0010550295 
#> 
#> $`3`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0042623085 -0.0017317275  0.5281054874 -0.3325010334  0.0108537142 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.3614197845  0.0009432483 -0.0002017400  0.0011560434 
#> 
#> $`4`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -1.309553e-02  3.261013e-03  1.608442e-01 -1.218245e-01 -2.989187e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  4.818154e-01  7.231707e-04  4.352509e-06  1.007466e-03 
#> 
#> $`5`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0011111428  0.0033156326  0.2990566807  0.0348620022 -0.0801683249 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.4658898975  0.0009954749 -0.0001656666  0.0008606358 
#> 
vcov(fit)
#> $`1`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    2.224532e-05  2.743978e-06 -5.546253e-06  5.372263e-06  1.426044e-05
#> mu[2,1]    2.743978e-06  4.246264e-05 -8.597176e-08  2.688383e-07 -6.085783e-06
#> beta[1,1] -5.546253e-06 -8.597176e-08  8.856829e-03  5.016226e-04 -6.328810e-04
#> beta[2,1]  5.372263e-06  2.688383e-07  5.016226e-04  8.222976e-03 -5.460700e-05
#> beta[1,2]  1.426044e-05 -6.085783e-06 -6.328810e-04 -5.460700e-05  7.838473e-03
#> beta[2,2]  1.561418e-06  2.505689e-05 -3.585433e-05 -5.711767e-04  4.374939e-04
#> psi[1,1]  -6.351944e-11  4.506438e-10 -6.469998e-08 -2.599004e-09 -2.268792e-09
#> psi[2,1]   1.052112e-09  1.585310e-09 -1.344905e-08 -4.601779e-08 -4.237816e-08
#> psi[2,2]   2.044659e-10 -5.689961e-10 -2.213162e-09  1.290755e-09 -6.456078e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]    1.561418e-06 -6.351944e-11  1.052112e-09  2.044659e-10
#> mu[2,1]    2.505689e-05  4.506438e-10  1.585310e-09 -5.689961e-10
#> beta[1,1] -3.585433e-05 -6.469998e-08 -1.344905e-08 -2.213162e-09
#> beta[2,1] -5.711767e-04 -2.599004e-09 -4.601779e-08  1.290755e-09
#> beta[1,2]  4.374939e-04 -2.268792e-09 -4.237816e-08 -6.456078e-09
#> beta[2,2]  7.234890e-03  3.311525e-09  1.103709e-08 -1.024606e-07
#> psi[1,1]   3.311525e-09  1.981401e-08  1.236960e-09  7.714360e-11
#> psi[2,1]   1.103709e-08  1.236960e-09  9.257228e-09  1.150607e-09
#> psi[2,2]  -1.024606e-07  7.714360e-11  1.150607e-09  1.716163e-08
#> 
#> $`2`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    3.711419e-05  1.027998e-06 -1.261093e-06 -1.486569e-06 -6.233835e-06
#> mu[2,1]    1.027998e-06  2.111878e-05 -5.441470e-07 -5.153025e-06  3.401096e-06
#> beta[1,1] -1.261093e-06 -5.441470e-07  7.020160e-03  1.240256e-03 -7.462438e-04
#> beta[2,1] -1.486569e-06 -5.153025e-06  1.240256e-03  9.418386e-03 -1.528442e-04
#> beta[1,2] -6.233835e-06  3.401096e-06 -7.462438e-04 -1.528442e-04  6.909722e-03
#> beta[2,2] -5.121771e-07 -6.252377e-06 -1.318085e-04 -9.992959e-04  1.212499e-03
#> psi[1,1]   1.730401e-10  4.488603e-10 -8.317430e-08 -4.759192e-09 -5.441007e-10
#> psi[2,1]   4.312815e-10  1.152262e-09 -1.540891e-09 -3.006155e-08 -4.177016e-08
#> psi[2,2]  -6.282394e-11 -1.487170e-10 -2.308168e-10 -5.641412e-10 -4.990596e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -5.121771e-07  1.730401e-10  4.312815e-10 -6.282394e-11
#> mu[2,1]   -6.252377e-06  4.488603e-10  1.152262e-09 -1.487170e-10
#> beta[1,1] -1.318085e-04 -8.317430e-08 -1.540891e-09 -2.308168e-10
#> beta[2,1] -9.992959e-04 -4.759192e-09 -3.006155e-08 -5.641412e-10
#> beta[1,2]  1.212499e-03 -5.441007e-10 -4.177016e-08 -4.990596e-09
#> beta[2,2]  9.204675e-03 -6.675282e-10 -4.393074e-09 -6.170902e-08
#> psi[1,1]  -6.675282e-10  1.249613e-08  2.199037e-09  3.880096e-10
#> psi[2,1]  -4.393074e-09  2.199037e-09  8.528402e-09  2.938625e-09
#> psi[2,2]  -6.170902e-08  3.880096e-10  2.938625e-09  2.226201e-08
#> 
#> $`3`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    4.014792e-05 -2.654772e-05 -4.976319e-06  3.488898e-08  6.951913e-06
#> mu[2,1]   -2.654772e-05  4.483617e-05 -7.484233e-06  1.159707e-05 -2.039475e-05
#> beta[1,1] -4.976319e-06 -7.484233e-06  8.624543e-03 -1.818945e-03  2.783360e-03
#> beta[2,1]  3.488898e-08  1.159707e-05 -1.818945e-03  1.025304e-02 -5.998133e-04
#> beta[1,2]  6.951913e-06 -2.039475e-05  2.783360e-03 -5.998133e-04  6.799070e-03
#> beta[2,2] -1.949085e-06  7.272884e-06 -6.214276e-04  3.312017e-03 -1.494257e-03
#> psi[1,1]  -1.436229e-09  1.121822e-09 -8.825067e-08  6.928958e-08 -1.226350e-08
#> psi[2,1]  -5.396676e-09 -2.352781e-09  1.363709e-07 -6.765281e-08  2.840558e-08
#> psi[2,2]   4.202724e-09 -3.174404e-10 -8.094461e-08  6.966999e-09 -5.267449e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -1.949085e-06 -1.436229e-09 -5.396676e-09  4.202724e-09
#> mu[2,1]    7.272884e-06  1.121822e-09 -2.352781e-09 -3.174404e-10
#> beta[1,1] -6.214276e-04 -8.825067e-08  1.363709e-07 -8.094461e-08
#> beta[2,1]  3.312017e-03  6.928958e-08 -6.765281e-08  6.966999e-09
#> beta[1,2] -1.494257e-03 -1.226350e-08  2.840558e-08 -5.267449e-09
#> beta[2,2]  8.032976e-03  3.709899e-09  4.545103e-09 -7.606474e-08
#> psi[1,1]   3.709899e-09  1.776434e-08 -3.802227e-09  8.295875e-10
#> psi[2,1]   4.545103e-09 -3.802227e-09  1.136226e-08 -4.703109e-09
#> psi[2,2]  -7.606474e-08  8.295875e-10 -4.703109e-09  2.675899e-08
#> 
#> $`4`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    1.043713e-05 -3.604407e-06  4.814483e-06 -1.627807e-06 -1.950342e-07
#> mu[2,1]   -3.604407e-06  3.796606e-05  3.521733e-07 -3.004568e-06  7.858689e-06
#> beta[1,1]  4.814483e-06  3.521733e-07  9.865937e-03  3.418339e-05  2.406001e-04
#> beta[2,1] -1.627807e-06 -3.004568e-06  3.418339e-05  1.342143e-02 -2.775421e-05
#> beta[1,2] -1.950342e-07  7.858689e-06  2.406001e-04 -2.775421e-05  5.469967e-03
#> beta[2,2]  7.301128e-08 -1.813230e-06 -3.518374e-06  3.344290e-04  1.495985e-05
#> psi[1,1]   1.858979e-10  6.042146e-10 -1.927525e-08  1.713954e-08  1.079478e-08
#> psi[2,1]   1.407520e-10 -3.191361e-09  6.775186e-09 -4.763078e-08 -6.118024e-08
#> psi[2,2]  -2.787952e-10 -8.532549e-10 -6.772983e-09  3.732606e-10 -7.497447e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]    7.301128e-08  1.858979e-10  1.407520e-10 -2.787952e-10
#> mu[2,1]   -1.813230e-06  6.042146e-10 -3.191361e-09 -8.532549e-10
#> beta[1,1] -3.518374e-06 -1.927525e-08  6.775186e-09 -6.772983e-09
#> beta[2,1]  3.344290e-04  1.713954e-08 -4.763078e-08  3.732606e-10
#> beta[1,2]  1.495985e-05  1.079478e-08 -6.118024e-08 -7.497447e-09
#> beta[2,2]  7.419051e-03 -1.701631e-09  1.858643e-08 -9.162032e-08
#> psi[1,1]  -1.701631e-09  1.045797e-08  6.374419e-11  1.159416e-12
#> psi[2,1]   1.858643e-08  6.374419e-11  7.297128e-09  9.050844e-11
#> psi[2,2]  -9.162032e-08  1.159416e-12  9.050844e-11  2.030208e-08
#> 
#> $`5`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    2.115779e-05 -6.312490e-06 -9.367185e-07 -7.440863e-06  2.766056e-07
#> mu[2,1]   -6.312490e-06  2.876499e-05  3.669808e-08  8.744799e-08 -8.395309e-07
#> beta[1,1] -9.367185e-07  3.669808e-08  9.208955e-03 -1.527446e-03  1.910781e-03
#> beta[2,1] -7.440863e-06  8.744799e-08 -1.527446e-03  8.067446e-03 -3.231548e-04
#> beta[1,2]  2.766056e-07 -8.395309e-07  1.910781e-03 -3.231548e-04  9.374542e-03
#> beta[2,2] -6.096502e-08 -7.853498e-06 -3.160643e-04  1.665061e-03 -1.546093e-03
#> psi[1,1]  -1.798955e-10 -2.749318e-11 -6.112602e-08  1.077609e-08 -2.402846e-09
#> psi[2,1]  -1.077826e-09 -4.445554e-10  1.336134e-08 -2.492198e-08 -2.717628e-08
#> psi[2,2]   5.204014e-10  2.457076e-10 -6.415383e-10 -7.780136e-09  2.272051e-08
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -6.096502e-08 -1.798955e-10 -1.077826e-09  5.204014e-10
#> mu[2,1]   -7.853498e-06 -2.749318e-11 -4.445554e-10  2.457076e-10
#> beta[1,1] -3.160643e-04 -6.112602e-08  1.336134e-08 -6.415383e-10
#> beta[2,1]  1.665061e-03  1.077609e-08 -2.492198e-08 -7.780136e-09
#> beta[1,2] -1.546093e-03 -2.402846e-09 -2.717628e-08  2.272051e-08
#> beta[2,2]  8.178012e-03  1.648080e-09  1.075499e-08 -8.224712e-08
#> psi[1,1]   1.648080e-09  1.981985e-08 -3.298357e-09  5.500458e-10
#> psi[2,1]   1.075499e-08 -3.298357e-09  8.842392e-09 -2.854522e-09
#> psi[2,2]  -8.224712e-08  5.500458e-10 -2.854522e-09  1.481453e-08
#> 
converged(fit)
#>    1    2    3    4    5 
#> TRUE TRUE TRUE TRUE TRUE 
confint(fit)
#> $`1`
#>                     est           se          z            p          2.5%
#> mu[1,1]    5.794708e-03 4.716494e-03  1.2286050 2.192200e-01 -0.0034494506
#> mu[2,1]    7.106203e-03 6.516337e-03  1.0905211 2.754837e-01 -0.0056655825
#> beta[1,1]  3.316128e-01 9.411073e-02  3.5236448 4.256545e-04  0.1471591382
#> beta[2,1] -1.976311e-02 9.068063e-02 -0.2179420 8.274743e-01 -0.1974938772
#> beta[1,2]  2.701811e-02 8.853515e-02  0.3051682 7.602381e-01 -0.1465075950
#> beta[2,2]  5.392600e-01 8.505816e-02  6.3398976 2.299180e-10  0.3725490805
#> psi[1,1]   9.953216e-04 1.407622e-04  7.0709425 1.538849e-12  0.0007194327
#> psi[2,1]   6.207966e-05 9.621449e-05  0.6452215 5.187836e-01 -0.0001264973
#> psi[2,2]   9.262859e-04 1.310024e-04  7.0707555 1.540925e-12  0.0006695259
#>                  97.5%
#> mu[1,1]   0.0150388673
#> mu[2,1]   0.0198779881
#> beta[1,1] 0.5160664146
#> beta[2,1] 0.1579676509
#> beta[1,2] 0.2005438120
#> beta[2,2] 0.7059709300
#> psi[1,1]  0.0012712105
#> psi[2,1]  0.0002506566
#> psi[2,2]  0.0011830459
#> 
#> $`2`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0028415736 6.092141e-03 -0.4664327 6.409058e-01 -1.478195e-02
#> mu[2,1]   -0.0199122174 4.595517e-03 -4.3329653 1.471143e-05 -2.891927e-02
#> beta[1,1]  0.5466784873 8.378640e-02  6.5246689 6.815191e-11  3.824602e-01
#> beta[2,1] -0.0201029591 9.704837e-02 -0.2071437 8.358976e-01 -2.103143e-01
#> beta[1,2] -0.0487578565 8.312474e-02 -0.5865625 5.574976e-01 -2.116793e-01
#> beta[2,2]  0.2974501649 9.594100e-02  3.1003448 1.932955e-03  1.094093e-01
#> psi[1,1]   0.0007904391 1.117861e-04  7.0709956 1.538260e-12  5.713423e-04
#> psi[2,1]   0.0001392242 9.234935e-05  1.5075819 1.316616e-01 -4.177719e-05
#> psi[2,2]   0.0010550295 1.492046e-04  7.0710247 1.537937e-12  7.625938e-04
#>                   97.5%
#> mu[1,1]    0.0090988039
#> mu[2,1]   -0.0109051687
#> beta[1,1]  0.7108968044
#> beta[2,1]  0.1701083473
#> beta[1,2]  0.1141636353
#> beta[2,2]  0.4854910618
#> psi[1,1]   0.0010095358
#> psi[2,1]   0.0003202256
#> psi[2,2]   0.0013474651
#> 
#> $`3`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0042623085 0.0063362387 -0.6726875 5.011461e-01 -0.0166811081
#> mu[2,1]   -0.0017317275 0.0066959813 -0.2586219 7.959270e-01 -0.0148556097
#> beta[1,1]  0.5281054874 0.0928684192  5.6865993 1.295940e-08  0.3460867306
#> beta[2,1] -0.3325010334 0.1012572782 -3.2837248 1.024449e-03 -0.5309616519
#> beta[1,2]  0.0108537142 0.0824564738  0.1316296 8.952773e-01 -0.1507580047
#> beta[2,2]  0.3614197845 0.0896268718  4.0324936 5.518812e-05  0.1857543438
#> psi[1,1]   0.0009432483 0.0001332829  7.0770384 1.472678e-12  0.0006820186
#> psi[2,1]  -0.0002017400 0.0001065939 -1.8926035 5.841061e-02 -0.0004106602
#> psi[2,2]   0.0011560434 0.0001635818  7.0670678 1.582416e-12  0.0008354290
#>                   97.5%
#> mu[1,1]    8.156491e-03
#> mu[2,1]    1.139215e-02
#> beta[1,1]  7.101242e-01
#> beta[2,1] -1.340404e-01
#> beta[1,2]  1.724654e-01
#> beta[2,2]  5.370852e-01
#> psi[1,1]   1.204478e-03
#> psi[2,1]   7.180211e-06
#> psi[2,2]   1.476658e-03
#> 
#> $`4`
#>                     est           se           z            p          2.5%
#> mu[1,1]   -1.309553e-02 3.230654e-03 -4.05352145 5.045237e-05 -0.0194274913
#> mu[2,1]    3.261013e-03 6.161660e-03  0.52924256 5.966372e-01 -0.0088156192
#> beta[1,1]  1.608442e-01 9.932742e-02  1.61933349 1.053755e-01 -0.0338339495
#> beta[2,1] -1.218245e-01 1.158509e-01 -1.05156303 2.930001e-01 -0.3488881471
#> beta[1,2] -2.989187e-02 7.395923e-02 -0.40416690 6.860900e-01 -0.1748492927
#> beta[2,2]  4.818154e-01 8.613391e-02  5.59379501 2.221592e-08  0.3129960777
#> psi[1,1]   7.231707e-04 1.022642e-04  7.07159172 1.531665e-12  0.0005227365
#> psi[2,1]   4.352509e-06 8.542323e-05  0.05095229 9.593635e-01 -0.0001630739
#> psi[2,2]   1.007466e-03 1.424854e-04  7.07066379 1.541943e-12  0.0007281999
#>                   97.5%
#> mu[1,1]   -0.0067635600
#> mu[2,1]    0.0153376449
#> beta[1,1]  0.3555223953
#> beta[2,1]  0.1052390781
#> beta[1,2]  0.1150655495
#> beta[2,2]  0.6506348037
#> psi[1,1]   0.0009236048
#> psi[2,1]   0.0001717790
#> psi[2,2]   0.0012867322
#> 
#> $`5`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0011111428 4.599760e-03 -0.2415654 8.091169e-01 -0.0101265064
#> mu[2,1]    0.0033156326 5.363300e-03  0.6182075 5.364385e-01 -0.0071962426
#> beta[1,1]  0.2990566807 9.596330e-02  3.1163651 1.830954e-03  0.1109720701
#> beta[2,1]  0.0348620022 8.981896e-02  0.3881363 6.979151e-01 -0.1411799273
#> beta[1,2] -0.0801683249 9.682222e-02 -0.8279951 4.076733e-01 -0.2699363827
#> beta[2,2]  0.4658898975 9.043236e-02  5.1518051 2.579910e-07  0.2886457282
#> psi[1,1]   0.0009954749 1.407830e-04  7.0709884 1.538340e-12  0.0007195453
#> psi[2,1]  -0.0001656666 9.403399e-05 -1.7617736 7.810755e-02 -0.0003499698
#> psi[2,2]   0.0008606358 1.217150e-04  7.0709132 1.539174e-12  0.0006220789
#>                  97.5%
#> mu[1,1]   7.904221e-03
#> mu[2,1]   1.382751e-02
#> beta[1,1] 4.871413e-01
#> beta[2,1] 2.109039e-01
#> beta[1,2] 1.095997e-01
#> beta[2,2] 6.431341e-01
#> psi[1,1]  1.271405e-03
#> psi[2,1]  1.863663e-05
#> psi[2,2]  1.099193e-03
#> 
plot(fit)









# }
```
