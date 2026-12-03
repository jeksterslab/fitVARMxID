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
  mu_fixed = FALSE,
  mu_free = NULL,
  mu_values = NULL,
  mu_lbound = NULL,
  mu_ubound = NULL,
  alpha_fixed = FALSE,
  alpha_free = NULL,
  alpha_values = NULL,
  alpha_lbound = NULL,
  alpha_ubound = NULL,
  beta_fixed = FALSE,
  beta_free = NULL,
  beta_values = NULL,
  beta_lbound = NULL,
  beta_ubound = NULL,
  psi_diag = FALSE,
  psi_fixed = FALSE,
  psi_d_free = NULL,
  psi_d_values = NULL,
  psi_d_lbound = NULL,
  psi_d_ubound = NULL,
  psi_d_equal = FALSE,
  psi_l_free = NULL,
  psi_l_values = NULL,
  psi_l_lbound = NULL,
  psi_l_ubound = NULL,
  nu_fixed = TRUE,
  nu_free = NULL,
  nu_values = NULL,
  nu_lbound = NULL,
  nu_ubound = NULL,
  theta_diag = TRUE,
  theta_fixed = TRUE,
  theta_d_free = NULL,
  theta_d_values = NULL,
  theta_d_lbound = NULL,
  theta_d_ubound = NULL,
  theta_d_equal = FALSE,
  theta_l_free = NULL,
  theta_l_values = NULL,
  theta_l_lbound = NULL,
  theta_l_ubound = NULL,
  mu0_fixed = TRUE,
  mu0_func = TRUE,
  mu0_free = NULL,
  mu0_values = NULL,
  mu0_lbound = NULL,
  mu0_ubound = NULL,
  sigma0_fixed = TRUE,
  sigma0_func = TRUE,
  sigma0_diag = FALSE,
  sigma0_d_free = NULL,
  sigma0_d_values = NULL,
  sigma0_d_lbound = NULL,
  sigma0_d_ubound = NULL,
  sigma0_d_equal = FALSE,
  sigma0_l_free = NULL,
  sigma0_l_values = NULL,
  sigma0_l_lbound = NULL,
  sigma0_l_ubound = NULL,
  robust = FALSE,
  method = c("ml", "ols"),
  start = c("data", "default"),
  seed = NULL,
  tries_explore = 100,
  tries_local = 100,
  max_attempts = 10,
  silent = FALSE,
  ncores = NULL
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

- path:

  Character string. Path to the directory where the individual fitted
  model objects are saved. The directory must already exist.

- prefix:

  Character string. Prefix used for the saved file names. Files are
  saved as `prefix_id.Rds`.

- overwrite:

  Logical. If `TRUE`, existing saved fitted model objects from a
  previous run are overwritten. If `FALSE`, existing files are left
  unchanged and are read from disk instead.

- mu_fixed:

  Logical. If `TRUE`, the set-point mean vector `mu` is fixed to
  `mu_values`. If `mu_fixed = TRUE` and `mu_values = NULL`, `mu` is
  fixed to a zero vector. If `FALSE`, `mu` is estimated.

- mu_free:

  Logical vector indicating which elements of `mu` are freely estimated.
  If `NULL`, all elements are free. Ignored if `mu_fixed = TRUE`.

- mu_values:

  Numeric vector of values for `mu`. If `mu_fixed = TRUE`, these are
  fixed values. If `mu_fixed = FALSE`, these are starting values. If
  `NULL`, defaults to a vector of zeros.

- mu_lbound:

  Numeric vector of lower bounds for `mu`. Ignored if `mu_fixed = TRUE`.

- mu_ubound:

  Numeric vector of upper bounds for `mu`. Ignored if `mu_fixed = TRUE`.

- alpha_fixed:

  Logical. If `TRUE`, the dynamic model intercept vector `alpha` is
  fixed to `alpha_values`. If `FALSE`, `alpha` is estimated.

- alpha_free:

  Logical vector indicating which elements of `alpha` are freely
  estimated. If `NULL`, all elements are free. Ignored if
  `alpha_fixed = TRUE`.

- alpha_values:

  Numeric vector of values for `alpha`. If `alpha_fixed = TRUE`, these
  are fixed values. If `alpha_fixed = FALSE`, these are starting values.
  If `NULL`, defaults to a vector of zeros.

- alpha_lbound:

  Numeric vector of lower bounds for `alpha`. Ignored if
  `alpha_fixed = TRUE`.

- alpha_ubound:

  Numeric vector of upper bounds for `alpha`. Ignored if
  `alpha_fixed = TRUE`.

- beta_fixed:

  Logical. If `TRUE`, the dynamic model coefficient matrix `beta` is
  fixed. If `FALSE`, `beta` is estimated.

- beta_free:

  Logical matrix indicating which elements of `beta` are freely
  estimated. If `NULL`, all elements are free. Ignored if
  `beta_fixed = TRUE`.

- beta_values:

  Numeric matrix. Values for `beta`. If `beta_fixed = TRUE`, these are
  fixed values; if `beta_fixed = FALSE`, these are starting values. If
  `NULL`, defaults to a diagonal matrix with -0.001 when `ct = TRUE` and
  0.001 when `ct = FALSE`.

- beta_lbound:

  Numeric matrix. Lower bounds for `beta`. Ignored if
  `beta_fixed = TRUE`. If `NULL` and `ct = FALSE`, defaults to `-2.5`.
  If `NULL` and `ct = TRUE`, defaults to `NA`.

- beta_ubound:

  Numeric matrix. Upper bounds for `beta`. Ignored if
  `beta_fixed = TRUE`. If `NULL` and `ct = FALSE`, defaults to `+2.5`.
  If `NULL` and `ct = TRUE`, diagonal upper bounds are set to `-1e-05`
  and the off-diagonals are set to `NA`.

- psi_diag:

  Logical. If `TRUE`, `psi` is diagonal. If `FALSE`, `psi` is symmetric.

- psi_fixed:

  Logical. If `TRUE`, the process noise covariance matrix `psi` is fixed
  using `psi_d_values` and `psi_l_values`. If `psi_d_values` is `NULL`
  it is fixed to a zero matrix. If `FALSE`, `psi` is estimated.

- psi_d_free:

  Logical vector indicating free/fixed status of the elements of
  `psi_d`. If `NULL`, all element of `psi_d` are free.

- psi_d_values:

  Numeric vector with starting values for `psi_d`. If
  `psi_fixed = TRUE`, these are fixed values. If `psi_fixed = FALSE`,
  these are starting values.

- psi_d_lbound:

  Numeric vector with lower bounds for `psi_d`.

- psi_d_ubound:

  Numeric vector with upper bounds for `psi_d`.

- psi_d_equal:

  Logical. When `TRUE`, all free diagonal elements of `psi_d` are
  constrained to be equal and estimated as a single shared parameter.
  Ignored if no diagonal elements are free.

- psi_l_free:

  Logical matrix indicating which strictly-lower-triangular elements of
  `psi_l` are free. If `NULL`, all element of `psi_l` are free. Ignored
  if `psi_diag = TRUE`.

- psi_l_values:

  Numeric matrix of starting values for the strictly-lower-triangular
  elements of `psi_l`.

- psi_l_lbound:

  Numeric matrix with lower bounds for `psi_l`.

- psi_l_ubound:

  Numeric matrix with upper bounds for `psi_l`.

- nu_fixed:

  Logical. If `TRUE`, the measurement model intercept vector `nu` is
  fixed to `nu_values`. If `FALSE`, `nu` is estimated.

- nu_free:

  Logical vector indicating which elements of `nu` are freely estimated.
  If `NULL`, all elements are free. Ignored if `nu_fixed = TRUE`.

- nu_values:

  Numeric vector of values for `nu`. If `nu_fixed = TRUE`, these are
  fixed values. If `nu_fixed = FALSE`, these are starting values. If
  `NULL`, defaults to a vector of zeros.

- nu_lbound:

  Numeric vector of lower bounds for `nu`. Ignored if `nu_fixed = TRUE`.

- nu_ubound:

  Numeric vector of upper bounds for `nu`. Ignored if `nu_fixed = TRUE`.

- theta_diag:

  Logical. If `TRUE`, `theta` is diagonal. If `FALSE`, `theta` is
  symmetric.

- theta_fixed:

  Logical. If `TRUE`, the measurement error covariance matrix `theta` is
  fixed using `theta_d_values` and `theta_l_values`. If `theta_d_values`
  is `NULL` it is fixed to a zero matrix. If `FALSE`, `theta` is
  estimated.

- theta_d_free:

  Logical vector indicating free/fixed status of the diagonal parameters
  `theta_d`. If `NULL`, all element of `theta_d` are free.

- theta_d_values:

  Numeric vector with starting values for `theta_d`. If
  `theta_fixed = TRUE`, these are fixed values. If
  `theta_fixed = FALSE`, these are starting values.

- theta_d_lbound:

  Numeric vector with lower bounds for `theta_d`.

- theta_d_ubound:

  Numeric vector with upper bounds for `theta_d`.

- theta_d_equal:

  Logical. When `TRUE`, all free diagonal elements of `theta_d` are
  constrained to be equal and estimated as a single shared parameter.
  Ignored if no diagonal elements are free.

- theta_l_free:

  Logical matrix indicating which strictly-lower-triangular elements of
  `theta_l` are free. If `NULL`, all element of `theta_l` are free.
  Ignored if `theta_diag = TRUE`.

- theta_l_values:

  Numeric matrix of starting values for the strictly-lower-triangular
  elements of `theta_l`.

- theta_l_lbound:

  Numeric matrix with lower bounds for `theta_l`.

- theta_l_ubound:

  Numeric matrix with upper bounds for `theta_l`.

- mu0_fixed:

  Logical. If `TRUE`, the initial mean vector `mu0` is fixed. If
  `mu0_fixed = TRUE` and `mu0_func = TRUE`, `mu0` is fixed to the
  implied stable mean vector. If `mu0_fixed = TRUE` and
  `mu0_values = NULL`, `mu0` is fixed to a zero vector. If `FALSE`,
  `mu0` is estimated. With one time series per id, a free `mu0` is
  weakly identified; `mu0` is an initial condition and is not reported
  by [`coef()`](https://rdrr.io/r/stats/coef.html),
  [`vcov()`](https://rdrr.io/r/stats/vcov.html),
  [`confint()`](https://rdrr.io/r/stats/confint.html),
  [`summary()`](https://rdrr.io/r/base/summary.html), or
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html).

- mu0_func:

  Logical. If `TRUE` and `mu0_fixed = TRUE`, `mu0` is fixed to the
  implied stable mean vector.

- mu0_free:

  Logical vector indicating which elements of `mu0` are free. Ignored if
  `mu0_fixed = TRUE`.

- mu0_values:

  Numeric vector of values for `mu0`. If `mu0_fixed = TRUE`, these are
  fixed values. If `mu0_fixed = FALSE`, these are starting values. If
  `NULL`, defaults to a vector of zeros. Ignored if `mu0_fixed = TRUE`
  and `mu0_func = TRUE`.

- mu0_lbound:

  Numeric vector of lower bounds for `mu0`. Ignored if
  `mu0_fixed = TRUE`.

- mu0_ubound:

  Numeric vector of upper bounds for `mu0`. Ignored if
  `mu0_fixed = TRUE`.

- sigma0_fixed:

  Logical. If `TRUE`, the initial condition covariance matrix `sigma0`
  is fixed using `sigma0_d_values` and `sigma0_l_values`. If
  `sigma0_fixed = TRUE` and `sigma0_func = TRUE`, `sigma0` is fixed to
  the implied stable covariance matrix. If `sigma0_fixed = TRUE` and
  `sigma0_d_values = NULL`, `sigma0` is fixed to a diffused matrix. With
  one time series per id, a free `sigma0` is weakly identified; `sigma0`
  is an initial condition and is not reported by
  [`coef()`](https://rdrr.io/r/stats/coef.html),
  [`vcov()`](https://rdrr.io/r/stats/vcov.html),
  [`confint()`](https://rdrr.io/r/stats/confint.html),
  [`summary()`](https://rdrr.io/r/base/summary.html), or
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html).

- sigma0_func:

  Logical. If `TRUE` and `sigma0_fixed = TRUE`, `sigma0` is fixed to the
  implied stable covariance matrix.

- sigma0_diag:

  Logical. If `TRUE`, `sigma0` is diagonal. If `FALSE`, `sigma0` is
  symmetric.

- sigma0_d_free:

  Logical vector indicating free/fixed status of the elements of
  `sigma0_d`. If `NULL`, all element of `sigma0_d` are free.

- sigma0_d_values:

  Numeric vector with starting values for `sigma0_d`. If
  `sigma0_fixed = TRUE`, these are fixed values. If
  `sigma0_fixed = FALSE`, these are starting values.

- sigma0_d_lbound:

  Numeric vector with lower bounds for `sigma0_d`.

- sigma0_d_ubound:

  Numeric vector with upper bounds for `sigma0_d`.

- sigma0_d_equal:

  Logical. When `TRUE`, all free diagonal elements of `sigma0_d` are
  constrained to be equal and estimated as a single shared parameter.
  Ignored if no diagonal elements are free.

- sigma0_l_free:

  Logical matrix indicating which strictly-lower-triangular elements of
  `sigma0_l` are free. If `NULL`, all element of `sigma0_l` are free.
  Ignored if `sigma0_diag = TRUE`.

- sigma0_l_values:

  Numeric matrix of starting values for the strictly-lower-triangular
  elements of `sigma0_l`.

- sigma0_l_lbound:

  Numeric matrix with lower bounds for `sigma0_l`.

- sigma0_l_ubound:

  Numeric matrix with upper bounds for `sigma0_l`.

- robust:

  Logical. If `TRUE`, calculate robust (sandwich) sampling
  variance-covariance matrix.

- method:

  Character string. If `"ml"` (the default), fit the state space model
  by maximum likelihood with the Kalman filter in OpenMx. If `"ols"`,
  estimate the discrete-time model without measurement error in closed
  form: the least squares regression of \\(\mathbf{y}\_{t}\\) on
  \\(\mathbf{y}\_{t - 1}\\) (iterated feasible generalized least squares
  when elements of `beta` are fixed), which is maximum likelihood
  conditional on the first observation. Only pairs of rows \\(t\\) and
  \\(t - 1\\) complete on every observed variable are used; with missing
  data, `method = "ml"`, which uses partially observed rows, is
  recommended. `method = "ols"` supports `ct = FALSE`,
  `theta_fixed = TRUE` with `theta_d_values = NULL`, `nu_fixed = TRUE`,
  `mu` or `alpha` free or fixed as a whole, free or fixed elements of
  `beta`, and a free `psi` (full or diagonal); other options stop with
  an error. The sampling covariance matrix is the inverse of the
  conditional information matrix (the delta method for `mu`); with
  `robust = TRUE` or `vcov(robust = TRUE)`, the
  heteroskedasticity-consistent sandwich. An `id` is reported as not
  converged when it has fewer than \\(k + 2\\) pairs of complete rows. A
  `beta` estimate that is not stable is reported with a warning. The -2
  log-likelihood (`-2LL`) is conditional and not comparable with that of
  `method = "ml"`. [`coef()`](https://rdrr.io/r/stats/coef.html),
  [`vcov()`](https://rdrr.io/r/stats/vcov.html),
  [`confint()`](https://rdrr.io/r/stats/confint.html),
  [`summary()`](https://rdrr.io/r/base/summary.html), and
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) work as with
  `method = "ml"`.

- start:

  Character string. Starting values of the free parameters whose values
  (`*_values`) are `NULL`. If `"data"` (the default), each `id` starts
  from estimates computed from its own data: the least squares
  regression of \\(\mathbf{y}\_{t}\\) on \\(\mathbf{y}\_{t - 1}\\) over
  pairs of complete rows for `beta`, `alpha`, and `psi`, the person
  means for `mu`, corrected Yule-Walker estimates when `theta` is
  estimated, and, when `ct = TRUE`, the drift matrix and diffusion
  matrix implied by these estimates and the mean time interval. Starting
  values are projected to the stable region and kept inside the bounds.
  An `id` with fewer than \\(k + 2\\) pairs of complete rows, where
  \\(k\\) is the number of observed variables, uses the default starting
  values. The fit starts with
  [`OpenMx::mxRun()`](https://rdrr.io/pkg/OpenMx/man/mxRun.html),
  followed, only if needed, by a short
  [`OpenMx::mxTryHard()`](https://rdrr.io/pkg/OpenMx/man/mxTryHard.html)
  and the rescue passes (controlled by `tries_explore`, `tries_local`,
  and `max_attempts`). A fit that ends at a boundary solution skips the
  rescue passes: a parameter sits at a bound that is not an allowed one
  and that the rescue passes cannot widen, its gradient points out of
  the admissible region, and the gradient of every other parameter is
  below `1e-2`. With `ct = TRUE`, this is typically a drift diagonal at
  its upper bound (`-1e-10`): the data look non-stationary. Such an `id`
  is reported as not converged (`fitting$boundary` is `TRUE`); its
  estimates are the constrained maximum, and its standard errors are not
  valid. If `"default"`, every `id` starts from the same default values
  (see the `*_values` arguments) and the fit starts with
  [`OpenMx::mxTryHard()`](https://rdrr.io/pkg/OpenMx/man/mxTryHard.html),
  as in fitVARMxID 1.0.6 and earlier. Values given in `*_values` are
  never replaced.

- seed:

  Random seed for reproducibility. Each id sets the seed before each of
  its fitting passes, so the fit of an id does not depend on `ncores` or
  on the other ids in `data`. The caller's random number stream is
  restored on exit.

- tries_explore:

  Integer. Number of extra tries for the wide exploration phase.

- tries_local:

  Integer. Number of extra tries for local polishing.

- max_attempts:

  Integer. Maximum number of remediation attempts after the first
  Hessian computation fails the criteria.

- silent:

  Logical. If `TRUE`, suppresses messages during the model fitting
  stage.

- ncores:

  Positive integer. Number of cores to use. Ids are fitted in parallel,
  one id per worker. `ncores` is capped at the number of ids and at the
  number of cores this R process may use (its CPU affinity, for example
  a SLURM or cgroup allocation, where available; otherwise all detected
  cores), so that workers do not oversubscribe the allocation. With
  `ncores > 1`, OpenMx uses one thread per worker. To avoid nested
  threading on a cluster, also set `OMP_NUM_THREADS=1` and
  `OPENBLAS_NUM_THREADS=1` (or the variable of your BLAS) before
  starting R. Parallel fitting uses forking on Linux and macOS and a
  socket cluster on Windows.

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

- robust:

  A list of output from
  [`OpenMx::imxRobustSE()`](https://rdrr.io/pkg/OpenMx/man/imxRobustSE.html)
  with argument `details = TRUE` for each `id` if `robust = TRUE`;
  otherwise `NULL`.

- fitting:

  A data frame with one row per `id`: the fitting pass that ended the
  fit (`step`), the test that accepted it (`criterion`), whether it
  ended at a boundary solution (`boundary`), and the time in seconds
  (`seconds`); see
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).

In addition, each individual fit is saved to disk as an `.Rds` file. If
a model fails for a given ID, an error object is saved as
`prefix_id_error.Rds`, and that ID is omitted from the returned collated
`varmxid` object.

## References

Hunter, M. D. (2017). State space modeling in an open source, modular,
structural equation modeling environment. *Structural Equation Modeling:
A Multidisciplinary Journal*, *25*(2), 307–324.
[doi:10.1080/10705511.2017.1369354](https://doi.org/10.1080/10705511.2017.1369354)

Neale, M. C., Hunter, M. D., Pritikin, S. M., Zahery, M., Brick, T. R.,
Kirkpatrick, R. M., Estabrook, R., Bates, T. C., Maes, H. H., & Boker,
S. M. (2015). OpenMx 2.0: Extended structural equation and statistical
modeling. *Psychometrika*, *81*(2), 535–549.
[doi:10.1007/s11336-014-9435-8](https://doi.org/10.1007/s11336-014-9435-8)

## See also

Other VAR Functions:
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md),
[`LDL()`](https://jeksterslab.github.io/fitVARMxID/reference/LDL.md),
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
#> See /tmp/Rtmp9NdWiY for the saved results.
print(fit)
#> Call:
#> FitVARMxIDSave(data = data, observed = paste0("y", seq_len(p)), 
#>     id = "id", center = TRUE, path = path, prefix = "fitvarmx_centered")
#> 
#> Convergence:
#> 100.0%
#> 
#> Estimated paramaters per individual.
#>   mu[1,1] mu[2,1] beta[1,1] beta[2,1] beta[1,2] beta[2,2] psi[1,1] psi[2,1]
#> 1  0.0058  0.0071    0.3316   -0.0198    0.0270    0.5393    1e-03    1e-04
#> 2 -0.0028 -0.0199    0.5467   -0.0201   -0.0488    0.2975    8e-04    1e-04
#> 3 -0.0043 -0.0017    0.5281   -0.3325    0.0109    0.3614    9e-04   -2e-04
#> 4 -0.0131  0.0033    0.1608   -0.1218   -0.0299    0.4818    7e-04    0e+00
#> 5 -0.0011  0.0033    0.2991    0.0349   -0.0802    0.4659    1e-03   -2e-04
#>   psi[2,2]
#> 1   0.0009
#> 2   0.0011
#> 3   0.0012
#> 4   0.0010
#> 5   0.0009
summary(fit)
#> Call:
#> FitVARMxIDSave(data = data, observed = paste0("y", seq_len(p)), 
#>     id = "id", center = TRUE, path = path, prefix = "fitvarmx_centered")
#> 
#> Convergence:
#> 100.0%
#> 
#> Estimated paramaters per individual.
#>   mu[1,1] mu[2,1] beta[1,1] beta[2,1] beta[1,2] beta[2,2] psi[1,1] psi[2,1]
#> 1  0.0058  0.0071    0.3316   -0.0198    0.0270    0.5393    1e-03    1e-04
#> 2 -0.0028 -0.0199    0.5467   -0.0201   -0.0488    0.2975    8e-04    1e-04
#> 3 -0.0043 -0.0017    0.5281   -0.3325    0.0109    0.3614    9e-04   -2e-04
#> 4 -0.0131  0.0033    0.1608   -0.1218   -0.0299    0.4818    7e-04    0e+00
#> 5 -0.0011  0.0033    0.2991    0.0349   -0.0802    0.4659    1e-03   -2e-04
#>   psi[2,2]
#> 1   0.0009
#> 2   0.0011
#> 3   0.0012
#> 4   0.0010
#> 5   0.0009
coef(fit)
#> $`1`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#>  5.794708e-03  7.106203e-03  3.316128e-01 -1.976311e-02  2.701811e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  5.392600e-01  9.953216e-04  6.207966e-05  9.262859e-04 
#> 
#> $`2`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0028415738 -0.0199122172  0.5466784931 -0.0201029611 -0.0487578580 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.2974501639  0.0007904391  0.0001392242  0.0010550294 
#> 
#> $`3`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0042622834 -0.0017317444  0.5281054350 -0.3325010444  0.0108537122 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.3614197703  0.0009432482 -0.0002017399  0.0011560434 
#> 
#> $`4`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -1.309553e-02  3.261013e-03  1.608442e-01 -1.218245e-01 -2.989187e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  4.818154e-01  7.231707e-04  4.352509e-06  1.007466e-03 
#> 
#> $`5`
#>       mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0011103680  0.0033150458  0.2990589771  0.0348644290 -0.0801678508 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.4658907351  0.0009954764 -0.0001656674  0.0008606443 
#> 
vcov(fit)
#> $`1`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    2.224532e-05  2.743971e-06 -5.547579e-06  5.372232e-06  1.426046e-05
#> mu[2,1]    2.743971e-06  4.246265e-05 -8.780914e-08  2.677779e-07 -6.087196e-06
#> beta[1,1] -5.547579e-06 -8.780914e-08  8.857203e-03  5.015809e-04 -6.331138e-04
#> beta[2,1]  5.372232e-06  2.677779e-07  5.015809e-04  8.222981e-03 -5.461177e-05
#> beta[1,2]  1.426046e-05 -6.087196e-06 -6.331138e-04 -5.461177e-05  7.838564e-03
#> beta[2,2]  1.560732e-06  2.505676e-05 -3.615775e-05 -5.713745e-04  4.374262e-04
#> psi[1,1]  -6.358841e-11  4.502629e-10 -6.476330e-08 -2.574865e-09 -2.287954e-09
#> psi[2,1]   1.051059e-09  1.583251e-09 -1.368890e-08 -4.612796e-08 -4.249324e-08
#> psi[2,2]   2.042807e-10 -5.697792e-10 -2.296828e-09  1.277223e-09 -6.479093e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]    1.560732e-06 -6.358841e-11  1.051059e-09  2.042807e-10
#> mu[2,1]    2.505676e-05  4.502629e-10  1.583251e-09 -5.697792e-10
#> beta[1,1] -3.615775e-05 -6.476330e-08 -1.368890e-08 -2.296828e-09
#> beta[2,1] -5.713745e-04 -2.574865e-09 -4.612796e-08  1.277223e-09
#> beta[1,2]  4.374262e-04 -2.287954e-09 -4.249324e-08 -6.479093e-09
#> beta[2,2]  7.235200e-03  3.239979e-09  1.076407e-08 -1.025724e-07
#> psi[1,1]   3.239979e-09  1.981859e-08  1.237162e-09  7.713097e-11
#> psi[2,1]   1.076407e-08  1.237162e-09  9.257568e-09  1.150910e-09
#> psi[2,2]  -1.025724e-07  7.713097e-11  1.150910e-09  1.716568e-08
#> 
#> $`2`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    3.711418e-05  1.027996e-06 -1.260795e-06 -1.486694e-06 -6.233724e-06
#> mu[2,1]    1.027996e-06  2.111878e-05 -5.443394e-07 -5.153192e-06  3.400902e-06
#> beta[1,1] -1.260795e-06 -5.443394e-07  7.020114e-03  1.240261e-03 -7.462274e-04
#> beta[2,1] -1.486694e-06 -5.153192e-06  1.240261e-03  9.418393e-03 -1.527772e-04
#> beta[1,2] -6.233724e-06  3.400902e-06 -7.462274e-04 -1.527772e-04  6.909636e-03
#> beta[2,2] -5.123351e-07 -6.253103e-06 -1.318089e-04 -9.994851e-04  1.212459e-03
#> psi[1,1]   1.731299e-10  4.489202e-10 -8.314551e-08 -4.709575e-09 -5.223794e-10
#> psi[2,1]   4.314445e-10  1.151870e-09 -1.440817e-09 -2.996053e-08 -4.162433e-08
#> psi[2,2]  -6.278280e-11 -1.490472e-10 -1.814755e-10 -5.148735e-10 -4.929024e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -5.123351e-07  1.731299e-10  4.314445e-10 -6.278280e-11
#> mu[2,1]   -6.253103e-06  4.489202e-10  1.151870e-09 -1.490472e-10
#> beta[1,1] -1.318089e-04 -8.314551e-08 -1.440817e-09 -1.814755e-10
#> beta[2,1] -9.994851e-04 -4.709575e-09 -2.996053e-08 -5.148735e-10
#> beta[1,2]  1.212459e-03 -5.223794e-10 -4.162433e-08 -4.929024e-09
#> beta[2,2]  9.204932e-03 -6.666767e-10 -4.495183e-09 -6.176824e-08
#> psi[1,1]  -6.666767e-10  1.249909e-08  2.199633e-09  3.881266e-10
#> psi[2,1]  -4.495183e-09  2.199633e-09  8.528340e-09  2.938874e-09
#> psi[2,2]  -6.176824e-08  3.881266e-10  2.938874e-09  2.226707e-08
#> 
#> $`3`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    4.014791e-05 -2.654772e-05 -4.975687e-06  3.587431e-08  6.951733e-06
#> mu[2,1]   -2.654772e-05  4.483617e-05 -7.484840e-06  1.159574e-05 -2.039435e-05
#> beta[1,1] -4.975687e-06 -7.484840e-06  8.624574e-03 -1.818951e-03  2.783339e-03
#> beta[2,1]  3.587431e-08  1.159574e-05 -1.818951e-03  1.025305e-02 -5.998021e-04
#> beta[1,2]  6.951733e-06 -2.039435e-05  2.783339e-03 -5.998021e-04  6.799040e-03
#> beta[2,2] -1.948558e-06  7.271626e-06 -6.214553e-04  3.311977e-03 -1.494290e-03
#> psi[1,1]  -1.435599e-09  1.121065e-09 -8.828060e-08  6.929526e-08 -1.224082e-08
#> psi[2,1]  -5.396019e-09 -2.353637e-09  1.364367e-07 -6.761295e-08  2.842119e-08
#> psi[2,2]   4.202682e-09 -3.175862e-10 -8.096827e-08  6.934501e-09 -5.269418e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -1.948558e-06 -1.435599e-09 -5.396019e-09  4.202682e-09
#> mu[2,1]    7.271626e-06  1.121065e-09 -2.353637e-09 -3.175862e-10
#> beta[1,1] -6.214553e-04 -8.828060e-08  1.364367e-07 -8.096827e-08
#> beta[2,1]  3.311977e-03  6.929526e-08 -6.761295e-08  6.934501e-09
#> beta[1,2] -1.494290e-03 -1.224082e-08  2.842119e-08 -5.269418e-09
#> beta[2,2]  8.032993e-03  3.690294e-09  4.607863e-09 -7.608918e-08
#> psi[1,1]   3.690294e-09  1.776843e-08 -3.803062e-09  8.297690e-10
#> psi[2,1]   4.607863e-09 -3.803062e-09  1.136223e-08 -4.702693e-09
#> psi[2,2]  -7.608918e-08  8.297690e-10 -4.702693e-09  2.676425e-08
#> 
#> $`4`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    1.043713e-05 -3.604407e-06  4.814343e-06 -1.628134e-06 -1.952082e-07
#> mu[2,1]   -3.604407e-06  3.796606e-05  3.521412e-07 -3.005197e-06  7.858903e-06
#> beta[1,1]  4.814343e-06  3.521412e-07  9.866176e-03  3.396414e-05  2.404741e-04
#> beta[2,1] -1.628134e-06 -3.005197e-06  3.396414e-05  1.342188e-02 -2.785417e-05
#> beta[1,2] -1.952082e-07  7.858903e-06  2.404741e-04 -2.785417e-05  5.469969e-03
#> beta[2,2]  7.302131e-08 -1.812866e-06 -3.579741e-06  3.344911e-04  1.500283e-05
#> psi[1,1]   1.858701e-10  6.042109e-10 -1.934652e-08  1.706053e-08  1.076870e-08
#> psi[2,1]   1.407334e-10 -3.190558e-09  6.722888e-09 -4.779379e-08 -6.113336e-08
#> psi[2,2]  -2.788884e-10 -8.533599e-10 -6.851002e-09  3.273060e-10 -7.507114e-09
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]    7.302131e-08  1.858701e-10  1.407334e-10 -2.788884e-10
#> mu[2,1]   -1.812866e-06  6.042109e-10 -3.190558e-09 -8.533599e-10
#> beta[1,1] -3.579741e-06 -1.934652e-08  6.722888e-09 -6.851002e-09
#> beta[2,1]  3.344911e-04  1.706053e-08 -4.779379e-08  3.273060e-10
#> beta[1,2]  1.500283e-05  1.076870e-08 -6.113336e-08 -7.507114e-09
#> beta[2,2]  7.418949e-03 -1.740210e-09  1.866956e-08 -9.160454e-08
#> psi[1,1]  -1.740210e-09  1.046051e-08  6.369992e-11  1.143595e-12
#> psi[2,1]   1.866956e-08  6.369992e-11  7.297108e-09  9.078168e-11
#> psi[2,2]  -9.160454e-08  1.143595e-12  9.078168e-11  2.030676e-08
#> 
#> $`5`
#>                 mu[1,1]       mu[2,1]     beta[1,1]     beta[2,1]     beta[1,2]
#> mu[1,1]    2.115794e-05 -6.312469e-06 -9.190044e-07 -7.449314e-06  2.698892e-07
#> mu[2,1]   -6.312469e-06  2.876533e-05  3.519352e-08  9.775922e-08 -8.258201e-07
#> beta[1,1] -9.190044e-07  3.519352e-08  9.208801e-03 -1.527249e-03  1.910789e-03
#> beta[2,1] -7.449314e-06  9.775922e-08 -1.527249e-03  8.067287e-03 -3.230575e-04
#> beta[1,2]  2.698892e-07 -8.258201e-07  1.910789e-03 -3.230575e-04  9.374406e-03
#> beta[2,2] -5.854603e-08 -7.867950e-06 -3.158720e-04  1.665061e-03 -1.545902e-03
#> psi[1,1]  -1.657901e-10 -2.951389e-11 -6.103854e-08  1.082830e-08 -2.376359e-09
#> psi[2,1]  -1.084868e-09 -4.358973e-10  1.339514e-08 -2.488312e-08 -2.717880e-08
#> psi[2,2]   5.232466e-10  2.351510e-10 -5.828241e-10 -7.678320e-09  2.280123e-08
#>               beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2]
#> mu[1,1]   -5.854603e-08 -1.657901e-10 -1.084868e-09  5.232466e-10
#> mu[2,1]   -7.867950e-06 -2.951389e-11 -4.358973e-10  2.351510e-10
#> beta[1,1] -3.158720e-04 -6.103854e-08  1.339514e-08 -5.828241e-10
#> beta[2,1]  1.665061e-03  1.082830e-08 -2.488312e-08 -7.678320e-09
#> beta[1,2] -1.545902e-03 -2.376359e-09 -2.717880e-08  2.280123e-08
#> beta[2,2]  8.177847e-03  1.723136e-09  1.076415e-08 -8.217944e-08
#> psi[1,1]   1.723136e-09  1.982448e-08 -3.299100e-09  5.501805e-10
#> psi[2,1]   1.076415e-08 -3.299100e-09  8.842627e-09 -2.854293e-09
#> psi[2,2]  -8.217944e-08  5.501805e-10 -2.854293e-09  1.481802e-08
#> 
converged(fit)
#>    1    2    3    4    5 
#> TRUE TRUE TRUE TRUE TRUE 
confint(fit)
#> $`1`
#>                     est           se          z            p          2.5%
#> mu[1,1]    5.794708e-03 4.716494e-03  1.2286049 2.192200e-01 -0.0034494510
#> mu[2,1]    7.106203e-03 6.516337e-03  1.0905210 2.754837e-01 -0.0056655832
#> beta[1,1]  3.316128e-01 9.411271e-02  3.5235705 4.257739e-04  0.1471552485
#> beta[2,1] -1.976311e-02 9.068065e-02 -0.2179419 8.274744e-01 -0.1974939289
#> beta[1,2]  2.701811e-02 8.853567e-02  0.3051664 7.602394e-01 -0.1465086095
#> beta[2,2]  5.392600e-01 8.505998e-02  6.3397616 2.301209e-10  0.3725455058
#> psi[1,1]   9.953216e-04 1.407785e-04  7.0701246 1.547946e-12  0.0007194008
#> psi[2,1]   6.207966e-05 9.621625e-05  0.6452097 5.187913e-01 -0.0001265007
#> psi[2,2]   9.262859e-04 1.310179e-04  7.0699199 1.550232e-12  0.0006694956
#>                  97.5%
#> mu[1,1]   0.0150388677
#> mu[2,1]   0.0198779885
#> beta[1,1] 0.5160703046
#> beta[2,1] 0.1579677027
#> beta[1,2] 0.2005448258
#> beta[2,2] 0.7059745048
#> psi[1,1]  0.0012712425
#> psi[2,1]  0.0002506601
#> psi[2,2]  0.0011830762
#> 
#> $`2`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0028415738 6.092141e-03 -0.4664327 6.409058e-01 -1.478195e-02
#> mu[2,1]   -0.0199122172 4.595518e-03 -4.3329650 1.471145e-05 -2.891927e-02
#> beta[1,1]  0.5466784931 8.378612e-02  6.5246902 6.814222e-11  3.824607e-01
#> beta[2,1] -0.0201029611 9.704841e-02 -0.2071437 8.358977e-01 -2.103143e-01
#> beta[1,2] -0.0487578580 8.312422e-02 -0.5865662 5.574951e-01 -2.116783e-01
#> beta[2,2]  0.2974501639 9.594234e-02  3.1003014 1.933238e-03  1.094066e-01
#> psi[1,1]   0.0007904391 1.117993e-04  7.0701592 1.547561e-12  5.713164e-04
#> psi[2,1]   0.0001392242 9.234901e-05  1.5075873 1.316602e-01 -4.177654e-05
#> psi[2,2]   0.0010550294 1.492216e-04  7.0702217 1.546864e-12  7.625606e-04
#>                   97.5%
#> mu[1,1]    0.0090988036
#> mu[2,1]   -0.0109051680
#> beta[1,1]  0.7108962754
#> beta[2,1]  0.1701084179
#> beta[1,2]  0.1141626174
#> beta[2,2]  0.4854936886
#> psi[1,1]   0.0010095617
#> psi[2,1]   0.0003202249
#> psi[2,2]   0.0013474983
#> 
#> $`3`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0042622834 0.0063362381 -0.6726836 5.011486e-01 -0.0166810819
#> mu[2,1]   -0.0017317444 0.0066959815 -0.2586244 7.959250e-01 -0.0148556269
#> beta[1,1]  0.5281054350 0.0928685834  5.6865887 1.296021e-08  0.3460863563
#> beta[2,1] -0.3325010444 0.1012573301 -3.2837232 1.024455e-03 -0.5309617646
#> beta[1,2]  0.0108537122 0.0824562885  0.1316299 8.952770e-01 -0.1507576436
#> beta[2,2]  0.3614197703 0.0896269664  4.0324892 5.518916e-05  0.1857541441
#> psi[1,1]   0.0009432482 0.0001332983  7.0762216 1.481379e-12  0.0006819884
#> psi[2,1]  -0.0002017399 0.0001065938 -1.8926055 5.841035e-02 -0.0004106599
#> psi[2,2]   0.0011560434 0.0001635978  7.0663739 1.590345e-12  0.0008353976
#>                   97.5%
#> mu[1,1]    8.156515e-03
#> mu[2,1]    1.139214e-02
#> beta[1,1]  7.101245e-01
#> beta[2,1] -1.340403e-01
#> beta[1,2]  1.724651e-01
#> beta[2,2]  5.370854e-01
#> psi[1,1]   1.204508e-03
#> psi[2,1]   7.179992e-06
#> psi[2,2]   1.476689e-03
#> 
#> $`4`
#>                     est           se           z            p          2.5%
#> mu[1,1]   -1.309553e-02 3.230654e-03 -4.05352143 5.045238e-05 -0.0194274914
#> mu[2,1]    3.261013e-03 6.161660e-03  0.52924258 5.966372e-01 -0.0088156191
#> beta[1,1]  1.608442e-01 9.932863e-02  1.61931387 1.053797e-01 -0.0338363082
#> beta[2,1] -1.218245e-01 1.158528e-01 -1.05154557 2.930081e-01 -0.3488919162
#> beta[1,2] -2.989187e-02 7.395924e-02 -0.40416683 6.860900e-01 -0.1748493153
#> beta[2,2]  4.818154e-01 8.613332e-02  5.59383319 2.221104e-08  0.3129972294
#> psi[1,1]   7.231707e-04 1.022766e-04  7.07073280 1.541176e-12  0.0005227122
#> psi[2,1]   4.352509e-06 8.542311e-05  0.05095236 9.593635e-01 -0.0001630737
#> psi[2,2]   1.007466e-03 1.425018e-04  7.06984888 1.551025e-12  0.0007281677
#>                   97.5%
#> mu[1,1]   -0.0067635600
#> mu[2,1]    0.0153376450
#> beta[1,1]  0.3555247534
#> beta[2,1]  0.1052428472
#> beta[1,2]  0.1150655730
#> beta[2,2]  0.6506336506
#> psi[1,1]   0.0009236292
#> psi[2,1]   0.0001717787
#> psi[2,2]   0.0012867644
#> 
#> $`5`
#>                     est           se          z            p          2.5%
#> mu[1,1]   -0.0011103680 4.599776e-03 -0.2413961 8.092482e-01 -0.0101257643
#> mu[2,1]    0.0033150458 5.363332e-03  0.6180945 5.365131e-01 -0.0071968918
#> beta[1,1]  0.2990589771 9.596250e-02  3.1164150 1.830644e-03  0.1109759341
#> beta[2,1]  0.0348644290 8.981808e-02  0.3881672 6.978923e-01 -0.1411757701
#> beta[1,2] -0.0801678508 9.682151e-02 -0.8279962 4.076726e-01 -0.2699345320
#> beta[2,2]  0.4658907351 9.043145e-02  5.1518662 2.579070e-07  0.2886483477
#> psi[1,1]   0.0009954764 1.407994e-04  7.0701728 1.547409e-12  0.0007195146
#> psi[2,1]  -0.0001656674 9.403524e-05 -1.7617588 7.811006e-02 -0.0003499731
#> psi[2,2]   0.0008606443 1.217293e-04  7.0701511 1.547651e-12  0.0006220594
#>                  97.5%
#> mu[1,1]   7.905028e-03
#> mu[2,1]   1.382698e-02
#> beta[1,1] 4.871420e-01
#> beta[2,1] 2.109046e-01
#> beta[1,2] 1.095988e-01
#> beta[2,2] 6.431331e-01
#> psi[1,1]  1.271438e-03
#> psi[2,1]  1.863827e-05
#> psi[2,2]  1.099229e-03
#> 
plot(fit)









# }
```
