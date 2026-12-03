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

- robust:

  A list of output from
  [`OpenMx::imxRobustSE()`](https://rdrr.io/pkg/OpenMx/man/imxRobustSE.html)
  with argument `details = TRUE` for each `id` if `robust = TRUE`.

- fitting:

  A data frame with one row per `id`: `step`, the fitting pass that
  ended the fit (`"run"`, `"tryhard"`, `"rescue1"`, or `"rescue2"`; see
  `start`; `"ols"` for `method = "ols"`), `criterion`, the test that
  accepted the fit (`"gradient"`: the largest absolute gradient is below
  `1e-2`; `"newton"`: the improvement in `-2LL` that a Newton step would
  still make is below `1e-4`; `NA` if the fit did not converge or for
  `method = "ols"`), `boundary`, `TRUE` if the fit did not converge
  because it ended at a boundary solution (see `start`), and `seconds`,
  the time spent fitting the `id`.

## Details

### Measurement Model

By default, the measurement model is given by \$\$ \mathbf{y}\_{i, t} =
\boldsymbol{\eta}\_{i, t} . \$\$ However, the full measurement model can
be parameterized as follows \$\$ \mathbf{y}\_{i, t} =
\boldsymbol{\nu}\_{i} + \boldsymbol{\Lambda} \boldsymbol{\eta}\_{i, t} +
\boldsymbol{\varepsilon}\_{i, t}, \quad \mathrm{with} \quad
\boldsymbol{\varepsilon}\_{i, t} \sim \mathcal{N} \left( \mathbf{0},
\boldsymbol{\Theta}\_{i} \right) \$\$ where \\(\mathbf{y}\_{i, t}\\),
\\(\boldsymbol{\eta}\_{i, t}\\), and \\(\boldsymbol{\varepsilon}\_{i,
t}\\) are random variables and \\(\boldsymbol{\nu}\_{i}\\),
\\(\boldsymbol{\Lambda}\\), and \\(\boldsymbol{\Theta}\_{i}\\) are model
parameters. \\(\mathbf{y}\_{i, t}\\) represents a vector of observed
random variables, \\(\boldsymbol{\eta}\_{i, t}\\) a vector of latent
random variables, and \\(\boldsymbol{\varepsilon}\_{i, t}\\) a vector of
random measurement errors, at time \\(t\\) and individual \\(i\\).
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
\mathbf{0}, \boldsymbol{\Psi}\_{i} \right) \$\$ where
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
\boldsymbol{\Psi}\_{i}^{\frac{1}{2}} \mathrm{d} \mathbf{W}\_{i, t} \$\$
note that \\(\mathrm{d}\boldsymbol{W}\\) is a Wiener process or Brownian
motion, which represents random fluctuations.

If `center = TRUE`, the dynamic structure is parameterized as follows
\$\$ \mathrm{d} \boldsymbol{\eta}\_{i, t} = \boldsymbol{\beta}\_{i}
\left( \boldsymbol{\eta}\_{i, t} - \boldsymbol{\mu}\_{i} \right)
\mathrm{d} t + \boldsymbol{\Psi}\_{i}^{\frac{1}{2}} \mathrm{d}
\mathbf{W}\_{i, t} \$\$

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
[`FitVARMxIDSave()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDSave.md),
[`LDL()`](https://jeksterslab.github.io/fitVARMxID/reference/LDL.md),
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
#> FitVARMxID(data = data, observed = paste0("y", seq_len(p)), id = "id", 
#>     center = TRUE)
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
#> Estimated paramaters per individual.
#>   alpha[1,1] alpha[2,1] beta[1,1] beta[2,1] beta[1,2] beta[2,2] psi[1,1]
#> 1     0.0037     0.0034    0.3316   -0.0198    0.0270    0.5393    1e-03
#> 2    -0.0023    -0.0140    0.5467   -0.0201   -0.0488    0.2975    8e-04
#> 3    -0.0020    -0.0025    0.5281   -0.3325    0.0109    0.3614    9e-04
#> 4    -0.0109     0.0001    0.1608   -0.1218   -0.0299    0.4818    7e-04
#> 5    -0.0005     0.0018    0.2991    0.0349   -0.0802    0.4659    1e-03
#>   psi[2,1] psi[2,2]
#> 1    1e-04   0.0009
#> 2    1e-04   0.0011
#> 3   -2e-04   0.0012
#> 4    0e+00   0.0010
#> 5   -2e-04   0.0009
summary(fit)
#> Call:
#> FitVARMxID(data = data, observed = paste0("y", seq_len(p)), id = "id", 
#>     center = FALSE)
#> 
#> Convergence:
#> 100.0%
#> 
#> Estimated paramaters per individual.
#>   alpha[1,1] alpha[2,1] beta[1,1] beta[2,1] beta[1,2] beta[2,2] psi[1,1]
#> 1     0.0037     0.0034    0.3316   -0.0198    0.0270    0.5393    1e-03
#> 2    -0.0023    -0.0140    0.5467   -0.0201   -0.0488    0.2975    8e-04
#> 3    -0.0020    -0.0025    0.5281   -0.3325    0.0109    0.3614    9e-04
#> 4    -0.0109     0.0001    0.1608   -0.1218   -0.0299    0.4818    7e-04
#> 5    -0.0005     0.0018    0.2991    0.0349   -0.0802    0.4659    1e-03
#>   psi[2,1] psi[2,2]
#> 1    1e-04   0.0009
#> 2    1e-04   0.0011
#> 3   -2e-04   0.0012
#> 4    0e+00   0.0010
#> 5   -2e-04   0.0009
coef(fit)
#> $`1`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#>  3.681113e-03  3.388633e-03  3.316128e-01 -1.976311e-02  2.701811e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  5.392600e-01  9.953216e-04  6.207966e-05  9.262859e-04 
#> 
#> $`2`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0022590236 -0.0140464491  0.5466784933 -0.0201029610 -0.0487578582 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.2974501651  0.0007904391  0.0001392242  0.0010550295 
#> 
#> $`3`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0019925643 -0.0025230684  0.5281054864 -0.3325010261  0.0108537075 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.3614197820  0.0009432483 -0.0002017400  0.0011560434 
#> 
#> $`4`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -1.089166e-02  9.437632e-05  1.608479e-01 -1.218304e-01 -2.989201e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  4.818154e-01  7.231711e-04  4.354433e-06  1.007466e-03 
#> 
#> $`5`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0005130395  0.0018096495  0.2990566797  0.0348620021 -0.0801683250 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.4658898986  0.0009954749 -0.0001656666  0.0008606358 
#> 
vcov(fit)
#> $`1`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  1.041603e-05  6.394345e-07 -5.053018e-05  1.065139e-06
#> alpha[2,1]  6.394345e-07  9.499927e-06 -2.800717e-06 -4.336061e-05
#> beta[1,1]  -5.053018e-05 -2.800717e-06  8.856889e-03  5.015310e-04
#> beta[2,1]   1.065139e-06 -4.336061e-05  5.015310e-04  8.222931e-03
#> beta[1,2]  -4.233800e-05 -5.314841e-06 -6.329216e-04 -5.456464e-05
#> beta[2,2]  -2.534345e-06 -3.652698e-05 -3.584136e-05 -5.711808e-04
#> psi[1,1]    3.365399e-10  1.977947e-10 -6.470658e-08 -2.572532e-09
#> psi[2,1]    1.041443e-09  9.400698e-10 -1.369338e-08 -4.607083e-08
#> psi[2,2]    2.112460e-10  4.625354e-10 -2.275876e-09  1.290121e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -4.233800e-05 -2.534345e-06  3.365399e-10  1.041443e-09
#> alpha[2,1] -5.314841e-06 -3.652698e-05  1.977947e-10  9.400698e-10
#> beta[1,1]  -6.329216e-04 -3.584136e-05 -6.470658e-08 -1.369338e-08
#> beta[2,1]  -5.456464e-05 -5.711808e-04 -2.572532e-09 -4.607083e-08
#> beta[1,2]   7.838460e-03  4.374772e-04 -2.280996e-09 -4.244621e-08
#> beta[2,2]   4.374772e-04  7.234849e-03  3.309699e-09  1.097313e-08
#> psi[1,1]   -2.280996e-09  3.309699e-09  1.981858e-08  1.237221e-09
#> psi[2,1]   -4.244621e-08  1.097313e-08  1.237221e-09  9.257455e-09
#> psi[2,2]   -6.455387e-09 -1.024623e-07  7.715611e-11  1.150952e-09
#>                 psi[2,2]
#> alpha[1,1]  2.112460e-10
#> alpha[2,1]  4.625354e-10
#> beta[1,1]  -2.275876e-09
#> beta[2,1]   1.290121e-09
#> beta[1,2]  -6.455387e-09
#> beta[2,2]  -1.024623e-07
#> psi[1,1]    7.715611e-11
#> psi[2,1]    1.150952e-09
#> psi[2,2]    1.716567e-08
#> 
#> $`2`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  1.032515e-05  1.895345e-06  4.494248e-06 -4.417080e-07
#> alpha[2,1]  1.895345e-06  1.388422e-05  4.962837e-07  3.217838e-06
#> beta[1,1]   4.494248e-06  4.962837e-07  7.019972e-03  1.240363e-03
#> beta[2,1]  -4.417080e-07  3.217838e-06  1.240363e-03  9.418239e-03
#> beta[1,2]   1.328035e-04  2.597433e-05 -7.460467e-04 -1.527326e-04
#> beta[2,2]   2.323305e-05  1.760401e-04 -1.316217e-04 -9.991328e-04
#> psi[1,1]   -1.459012e-10  2.924719e-10 -8.312989e-08 -4.725233e-09
#> psi[2,1]   -5.814951e-10  6.486686e-10 -1.315880e-09 -2.991108e-08
#> psi[2,2]   -1.331193e-10 -1.333446e-09 -1.276239e-10 -4.794580e-10
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1]  1.328035e-04  2.323305e-05 -1.459012e-10 -5.814951e-10
#> alpha[2,1]  2.597433e-05  1.760401e-04  2.924719e-10  6.486686e-10
#> beta[1,1]  -7.460467e-04 -1.316217e-04 -8.312989e-08 -1.315880e-09
#> beta[2,1]  -1.527326e-04 -9.991328e-04 -4.725233e-09 -2.991108e-08
#> beta[1,2]   6.909493e-03  1.212528e-03 -5.036502e-10 -4.166019e-08
#> beta[2,2]   1.212528e-03  9.204500e-03 -6.545388e-10 -4.246608e-09
#> psi[1,1]   -5.036502e-10 -6.545388e-10  1.249909e-08  2.199567e-09
#> psi[2,1]   -4.166019e-08 -4.246608e-09  2.199567e-09  8.528326e-09
#> psi[2,2]   -4.876555e-09 -6.159176e-08  3.881168e-10  2.938911e-09
#>                 psi[2,2]
#> alpha[1,1] -1.331193e-10
#> alpha[2,1] -1.333446e-09
#> beta[1,1]  -1.276239e-10
#> beta[2,1]  -4.794580e-10
#> beta[1,2]  -4.876555e-09
#> beta[2,2]  -6.159176e-08
#> psi[1,1]    3.881168e-10
#> psi[2,1]    2.938911e-09
#> psi[2,2]    2.226708e-08
#> 
#> $`3`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.428507e-06 -2.010188e-06  3.931319e-05 -8.900656e-06
#> alpha[2,1] -2.010188e-06  1.178477e-05 -1.526271e-05  5.685334e-05
#> beta[1,1]   3.931319e-05 -1.526271e-05  8.624527e-03 -1.818916e-03
#> beta[2,1]  -8.900656e-06  5.685334e-05 -1.818916e-03  1.025285e-02
#> beta[1,2]   2.713922e-05 -1.585594e-05  2.783320e-03 -5.997773e-04
#> beta[2,2]  -6.234421e-06  3.202361e-05 -6.213643e-04  3.312014e-03
#> psi[1,1]   -1.087413e-09  5.411397e-10 -8.825705e-08  6.936820e-08
#> psi[2,1]   -1.889997e-09 -3.575516e-09  1.364836e-07 -6.734702e-08
#> psi[2,2]    1.632355e-09  1.091841e-09 -8.097619e-08  6.851048e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1]  2.713922e-05 -6.234421e-06 -1.087413e-09 -1.889997e-09
#> alpha[2,1] -1.585594e-05  3.202361e-05  5.411397e-10 -3.575516e-09
#> beta[1,1]   2.783320e-03 -6.213643e-04 -8.825705e-08  1.364836e-07
#> beta[2,1]  -5.997773e-04  3.312014e-03  6.936820e-08 -6.734702e-08
#> beta[1,2]   6.799005e-03 -1.494162e-03 -1.226160e-08  2.843860e-08
#> beta[2,2]  -1.494162e-03  8.032821e-03  3.789917e-09  4.741054e-09
#> psi[1,1]   -1.226160e-08  3.789917e-09  1.776843e-08 -3.803038e-09
#> psi[2,1]    2.843860e-08  4.741054e-09 -3.803038e-09  1.136211e-08
#> psi[2,2]   -5.266996e-09 -7.611967e-08  8.297596e-10 -4.702598e-09
#>                 psi[2,2]
#> alpha[1,1]  1.632355e-09
#> alpha[2,1]  1.091841e-09
#> beta[1,1]  -8.097619e-08
#> beta[2,1]   6.851048e-09
#> beta[1,2]  -5.266996e-09
#> beta[2,2]  -7.611967e-08
#> psi[1,1]    8.297596e-10
#> psi[2,1]   -4.702598e-09
#> psi[2,2]    2.676419e-08
#> 
#> $`4`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.037913e-06  5.984522e-08  1.324650e-04 -9.110416e-07
#> alpha[2,1]  5.984522e-08  1.220615e-05  1.234830e-06  1.728975e-04
#> beta[1,1]   1.324650e-04  1.234830e-06  9.865886e-03  3.471228e-05
#> beta[2,1]  -9.110416e-07  1.728975e-04  3.471228e-05  1.342018e-02
#> beta[1,2]  -1.461532e-05  3.640147e-06  2.406046e-04 -2.742990e-05
#> beta[2,2]  -8.707391e-08 -2.073898e-05 -3.455140e-06  3.348358e-04
#> psi[1,1]   -1.130772e-10  5.665092e-10 -1.923846e-08  1.720096e-08
#> psi[2,1]    3.072835e-10 -2.318418e-09  6.486594e-09 -4.740274e-08
#> psi[2,2]   -3.232558e-10 -1.708487e-10 -6.732492e-09  5.217349e-10
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -1.461532e-05 -8.707391e-08 -1.130772e-10  3.072835e-10
#> alpha[2,1]  3.640147e-06 -2.073898e-05  5.665092e-10 -2.318418e-09
#> beta[1,1]   2.406046e-04 -3.455140e-06 -1.923846e-08  6.486594e-09
#> beta[2,1]  -2.742990e-05  3.348358e-04  1.720096e-08 -4.740274e-08
#> beta[1,2]   5.469894e-03  1.505541e-05  1.078947e-08 -6.125068e-08
#> beta[2,2]   1.505541e-05  7.418924e-03 -1.679949e-09  1.860266e-08
#> psi[1,1]    1.078947e-08 -1.679949e-09  1.046050e-08  6.373411e-11
#> psi[2,1]   -6.125068e-08  1.860266e-08  6.373411e-11  7.297245e-09
#> psi[2,2]   -7.465525e-09 -9.152532e-08  1.186329e-12  9.086353e-11
#>                 psi[2,2]
#> alpha[1,1] -3.232558e-10
#> alpha[2,1] -1.708487e-10
#> beta[1,1]  -6.732492e-09
#> beta[2,1]   5.217349e-10
#> beta[1,2]  -7.465525e-09
#> beta[2,2]  -9.152532e-08
#> psi[1,1]    1.186329e-12
#> psi[2,1]    9.086353e-11
#> psi[2,2]    2.030666e-08
#> 
#> $`5`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.968763e-06 -1.649479e-06  3.243390e-06 -5.833960e-06
#> alpha[2,1] -1.649479e-06  8.582762e-06 -5.970572e-07  3.749414e-06
#> beta[1,1]   3.243390e-06 -5.970572e-07  9.208974e-03 -1.527522e-03
#> beta[2,1]  -5.833960e-06  3.749414e-06 -1.527522e-03  8.067548e-03
#> beta[1,2]  -2.883239e-05  4.308606e-06  1.910831e-03 -3.233210e-04
#> beta[2,2]   4.102479e-06 -2.945726e-05 -3.160821e-04  1.665110e-03
#> psi[1,1]   -1.882216e-10 -2.014697e-12 -6.114572e-08  1.077578e-08
#> psi[2,1]   -6.860360e-10 -2.633017e-10  1.329431e-08 -2.490622e-08
#> psi[2,2]    3.084101e-10  3.771107e-10 -6.290822e-10 -7.809015e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -2.883239e-05  4.102479e-06 -1.882216e-10 -6.860360e-10
#> alpha[2,1]  4.308606e-06 -2.945726e-05 -2.014697e-12 -2.633017e-10
#> beta[1,1]   1.910831e-03 -3.160821e-04 -6.114572e-08  1.329431e-08
#> beta[2,1]  -3.233210e-04  1.665110e-03  1.077578e-08 -2.490622e-08
#> beta[1,2]   9.374504e-03 -1.546014e-03 -2.415073e-09 -2.722900e-08
#> beta[2,2]  -1.546014e-03  8.177921e-03  1.669496e-09  1.075464e-08
#> psi[1,1]   -2.415073e-09  1.669496e-09  1.982442e-08 -3.299179e-09
#> psi[2,1]   -2.722900e-08  1.075464e-08 -3.299179e-09  8.842633e-09
#> psi[2,2]    2.273173e-08 -8.224376e-08  5.501944e-10 -2.854328e-09
#>                 psi[2,2]
#> alpha[1,1]  3.084101e-10
#> alpha[2,1]  3.771107e-10
#> beta[1,1]  -6.290822e-10
#> beta[2,1]  -7.809015e-09
#> beta[1,2]   2.273173e-08
#> beta[2,2]  -8.224376e-08
#> psi[1,1]    5.501944e-10
#> psi[2,1]   -2.854328e-09
#> psi[2,2]    1.481766e-08
#> 
converged(fit)
#>    1    2    3    4    5 
#> TRUE TRUE TRUE TRUE TRUE 
confint(fit)
#> $`1`
#>                      est           se          z            p          2.5%
#> alpha[1,1]  3.681113e-03 3.227388e-03  1.1405857 2.540424e-01 -0.0026444518
#> alpha[2,1]  3.388633e-03 3.082195e-03  1.0994220 2.715840e-01 -0.0026523583
#> beta[1,1]   3.316128e-01 9.411105e-02  3.5236328 4.256737e-04  0.1471585128
#> beta[2,1]  -1.976311e-02 9.068038e-02 -0.2179425 8.274739e-01 -0.1974933919
#> beta[1,2]   2.701811e-02 8.853508e-02  0.3051684 7.602379e-01 -0.1465074564
#> beta[2,2]   5.392600e-01 8.505792e-02  6.3399156 2.298910e-10  0.3725495548
#> psi[1,1]    9.953216e-04 1.407785e-04  7.0701260 1.547931e-12  0.0007194009
#> psi[2,1]    6.207966e-05 9.621567e-05  0.6452136 5.187888e-01 -0.0001264996
#> psi[2,2]    9.262859e-04 1.310178e-04  7.0699235 1.550191e-12  0.0006694957
#>                   97.5%
#> alpha[1,1] 0.0100066776
#> alpha[2,1] 0.0094296248
#> beta[1,1]  0.5160670401
#> beta[2,1]  0.1579671657
#> beta[1,2]  0.2005436734
#> beta[2,2]  0.7059704559
#> psi[1,1]   0.0012712424
#> psi[2,1]   0.0002506589
#> psi[2,2]   0.0011830761
#> 
#> $`2`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0022590236 3.213277e-03 -0.7030280 4.820383e-01 -8.556930e-03
#> alpha[2,1] -0.0140464491 3.726153e-03 -3.7696918 1.634493e-04 -2.134958e-02
#> beta[1,1]   0.5466784933 8.378527e-02  6.5247565 6.811211e-11  3.824624e-01
#> beta[2,1]  -0.0201029610 9.704761e-02 -0.2071453 8.358964e-01 -2.103128e-01
#> beta[1,2]  -0.0487578582 8.312336e-02 -0.5865723 5.574910e-01 -2.116767e-01
#> beta[2,2]   0.2974501651 9.594009e-02  3.1003741 1.932763e-03  1.094110e-01
#> psi[1,1]    0.0007904391 1.117993e-04  7.0701583 1.547570e-12  5.713164e-04
#> psi[2,1]    0.0001392242 9.234894e-05  1.5075885 1.316599e-01 -4.177639e-05
#> psi[2,2]    0.0010550295 1.492216e-04  7.0702209 1.546873e-12  7.625606e-04
#>                    97.5%
#> alpha[1,1]  0.0040388831
#> alpha[2,1] -0.0067433230
#> beta[1,1]   0.7108946081
#> beta[2,1]   0.1701068672
#> beta[1,2]   0.1141609346
#> beta[2,2]   0.4854892808
#> psi[1,1]    0.0010095617
#> psi[2,1]    0.0003202248
#> psi[2,2]    0.0013474984
#> 
#> $`3`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0019925643 0.0030705874 -0.6489196 5.163903e-01 -0.0080108049
#> alpha[2,1] -0.0025230684 0.0034328952 -0.7349681 4.623589e-01 -0.0092514194
#> beta[1,1]   0.5281054864 0.0928683340  5.6866045 1.295901e-08  0.3460868965
#> beta[2,1]  -0.3325010261 0.1012563388 -3.2837552 1.024339e-03 -0.5309598033
#> beta[1,2]   0.0108537075 0.0824560818  0.1316302 8.952768e-01 -0.1507572431
#> beta[2,2]   0.3614197820 0.0896260037  4.0325326 5.517896e-05  0.1857560427
#> psi[1,1]    0.0009432483 0.0001332983  7.0762220 1.481375e-12  0.0006819884
#> psi[2,1]   -0.0002017400 0.0001065932 -1.8926156 5.840900e-02 -0.0004106588
#> psi[2,2]    0.0011560434 0.0001635976  7.0663819 1.590254e-12  0.0008353979
#>                    97.5%
#> alpha[1,1]  4.025676e-03
#> alpha[2,1]  4.205283e-03
#> beta[1,1]   7.101241e-01
#> beta[2,1]  -1.340422e-01
#> beta[1,2]   1.724647e-01
#> beta[2,2]   5.370835e-01
#> psi[1,1]    1.204508e-03
#> psi[2,1]    7.178876e-06
#> psi[2,2]    1.476689e-03
#> 
#> $`4`
#>                      est           se           z            p          2.5%
#> alpha[1,1] -1.089166e-02 3.006312e-03 -3.62293080 2.912838e-04 -0.0167839249
#> alpha[2,1]  9.437632e-05 3.493730e-03  0.02701305 9.784493e-01 -0.0067532096
#> beta[1,1]   1.608479e-01 9.932717e-02  1.61937489 1.053666e-01 -0.0338297502
#> beta[2,1]  -1.218304e-01 1.158455e-01 -1.05166255 2.929544e-01 -0.3488833394
#> beta[1,2]  -2.989201e-02 7.395873e-02 -0.40417147 6.860866e-01 -0.1748484597
#> beta[2,2]   4.818154e-01 8.613318e-02  5.59384220 2.220988e-08  0.3129974706
#> psi[1,1]    7.231711e-04 1.022766e-04  7.07074003 1.541096e-12  0.0005227127
#> psi[2,1]    4.354433e-06 8.542392e-05  0.05097440 9.593459e-01 -0.0001630734
#> psi[2,2]    1.007466e-03 1.425015e-04  7.06986162 1.550883e-12  0.0007281678
#>                    97.5%
#> alpha[1,1] -0.0049993975
#> alpha[2,1]  0.0069419623
#> beta[1,1]   0.3555255967
#> beta[2,1]   0.1052226215
#> beta[1,2]   0.1150644414
#> beta[2,2]   0.6506333151
#> psi[1,1]    0.0009236295
#> psi[2,1]    0.0001717822
#> psi[2,2]    0.0012867632
#> 
#> $`5`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0005130395 3.157335e-03 -0.1624913 8.709190e-01 -0.0067013020
#> alpha[2,1]  0.0018096495 2.929635e-03  0.6177047 5.367700e-01 -0.0039323298
#> beta[1,1]   0.2990566797 9.596340e-02  3.1163619 1.830974e-03  0.1109718769
#> beta[2,1]   0.0348620021 8.981953e-02  0.3881339 6.979170e-01 -0.1411810395
#> beta[1,2]  -0.0801683250 9.682202e-02 -0.8279968 4.076723e-01 -0.2699360025
#> beta[2,2]   0.4658898986 9.043186e-02  5.1518337 2.579518e-07  0.2886467105
#> psi[1,1]    0.0009954749 1.407992e-04  7.0701730 1.547407e-12  0.0007195135
#> psi[2,1]   -0.0001656666 9.403527e-05 -1.7617496 7.811161e-02 -0.0003499724
#> psi[2,2]    0.0008606358 1.217278e-04  7.0701661 1.547483e-12  0.0006220537
#>                   97.5%
#> alpha[1,1] 5.675223e-03
#> alpha[2,1] 7.551629e-03
#> beta[1,1]  4.871415e-01
#> beta[2,1]  2.109050e-01
#> beta[1,2]  1.095994e-01
#> beta[2,2]  6.431331e-01
#> psi[1,1]   1.271436e-03
#> psi[2,1]   1.863914e-05
#> psi[2,2]   1.099218e-03
#> 
plot(fit)









# }
```
