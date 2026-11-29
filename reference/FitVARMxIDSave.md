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
#> See /tmp/RtmpuuG5wB for the saved results.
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









# }
```
