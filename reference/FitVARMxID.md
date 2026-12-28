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
  of pairs of complete rows (`n`), whether `effects` is stable
  (`stable`), whether the `id` converged (`converged`), and the time in
  seconds (`seconds`) (`method = "ols"`). With `method = "ml"`, the
  OpenMx models are in internal units (see the section Units): use the
  methods.

- converged:

  A logical vector indicating converged cases.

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

  A data frame with one row per `id`: `step`, the fitting pass that
  ended the fit (`"run"`, `"tryhard"`, `"rescue1"`, `"rescue2"`,
  `"restart"`, `"peer"`, or `"optimizer"`; see `start` and
  [`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md);
  `"ols"` for `method = "ols"`; `"skipped"` for an `id` that was not
  fitted), `criterion`, the test that accepted the fit (`"gradient"`:
  the largest absolute gradient is below `1e-2`; `"newton"`: the Newton
  decrement, twice the improvement in `-2LL` that a Newton step would
  still make, is below `1e-4`; `NA` if the fit did not converge or for
  `method = "ols"`), `boundary`, `TRUE` if the fit did not converge
  because it ended at a boundary solution (see `start`), and `seconds`,
  the time spent fitting the `id`.

- diagnostics:

  A data frame with one row per `id` (see
  [`converged()`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)
  with `details = TRUE`): the data, the fit, the estimates, and, for an
  `id` that did not converge, the `reason` (`"data"`, `"error"`,
  `"status"`, `"hessian"`, `"bounds"`, or `"gradient"`) and a `message`.

- scale:

  The units each `id` was fitted in (see the section Units): `observed`,
  a matrix with one row per `id` and one column per observed variable,
  and `time`, one value per `id`. All are 1 with `scale = FALSE` and
  `method = "ols"`.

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
\\(\boldsymbol{\Theta}\_{i}\\) is zero (`error = "none"`, the default),
diagonal (`"diag"`), or symmetric (`"full"`).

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
\$\$ where \\(\boldsymbol{W}\\) is a Wiener process (Brownian motion)
and \\(\mathrm{d}\boldsymbol{W}\\) its increment, which represents
random fluctuations.

If `center = TRUE`, the dynamic structure is parameterized as follows
\$\$ \mathrm{d} \boldsymbol{\eta}\_{i, t} = \boldsymbol{\beta}\_{i}
\left( \boldsymbol{\eta}\_{i, t} - \boldsymbol{\mu}\_{i} \right)
\mathrm{d} t + \boldsymbol{\Psi}\_{i}^{\frac{1}{2}} \mathrm{d}
\boldsymbol{W}\_{i, t} \$\$

### Notation

The blocks of the arguments `free`, `values`, `lbound`, `ubound`, and
`equal`, their symbols, and their names in the output:

|  |  |  |
|----|----|----|
| **Block** | **Symbol** | **Output** |
| `setpoint` | \\(\boldsymbol{\mu}\\) | `mu[i,1]` |
| `intercept` | \\(\boldsymbol{\alpha}\\) | `alpha[i,1]` |
| `effects` | \\(\boldsymbol{\beta}\\) | `beta[i,j]`, from variable `j` to variable `i` |
| `noise` | \\(\boldsymbol{\Psi}\\) | `psi[i,j]` |
| `obs_intercept` | \\(\boldsymbol{\nu}\\) | `nu[i,1]` |
| `error` | \\(\boldsymbol{\Theta}\\) | `theta[i,j]` |
| `init_mean` | \\(\boldsymbol{\mu}\_{0}\\) | not reported |
| `init_cov` | \\(\boldsymbol{\Sigma}\_{0}\\) | not reported |

[`Parameters()`](https://jeksterslab.github.io/fitVARMxID/reference/Parameters.md)
gives the block and the variables of each parameter.

## Convergence and failed ids

An `id` has converged when the optimizer status is 0, the gradient (or
the Newton step) meets its criterion, the Hessian is positive definite
(so that the sampling covariance matrix exists), and no estimate sits at
a bound that is not allowed (a variance at its lower bound is allowed).
The model of an `id` is never changed to make it converge: only the
fitting effort (starting values, tries, optimizer) is.

Before fitting, an `id` is skipped (`reason = "data"`) when it has fewer
than \\(k + 2\\) time points complete on every observed variable, an
observed variable that is constant or all missing, an infinite value,
or, with `ct = TRUE`, a missing, infinite, duplicated, or decreasing
`time`. Rows with a missing `id` are not used (with a warning). An error
while building or fitting one `id` marks that `id` (`reason = "error"`);
the other ids are fitted. One warning at the end of the call gives the
number of ids that did not converge, by reason, and one the number of
converged ids with a variance at its lower bound (about zero; its
standard error is not usable, and a Wald test of a zero variance is not
valid). Another warning gives the number of converged ids with a
variance estimated near zero (`var_near_zero`).

`var_near_zero` in
[`converged()`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)
with `details = TRUE` names the variances of `noise` and `error`
estimated at or below `1e-4` times the variance of their variable in the
data (the flag does not depend on the units), and a matrix whose
correlation matrix has a smallest eigenvalue at or below `1e-4`
(`"theta (near singular)"`: correlations of about -1 or 1).
`psi_eigen_min` and `theta_eigen_min` are the smallest eigenvalues of
the covariance matrices, in the units of the data. If such a variance,
or eigenvalue, is in fact zero, the standard errors of that `id`, also
those of `effects` and of the other variances, are too small, since they
treat the variance as known: in a simulation (2026), the coverage of the
95 percent Wald intervals was .33 to .61 for these ids and .94 to .97
for the others; with a near singular `error`, .51 to .97. A fit with a
variance near zero that has free covariances runs once more from a
positive variance (`step = "restart"`), since the optimizer can stop
there when a better solution exists; the better fit is kept. The same
holds for any free variance that stops near zero while the likelihood
still improves as the variance grows: there the gradient of its
parameter is close to zero, so the optimizer does not move it (for
example, from a starting value of the `error` variance near zero). Such
an `id` still counts as converged. The restart looks for a variance at
or below `1e-4` in the units of the data: if the variables have a small
scale (variances near `1e-4`), rescale them first.

The standard errors come from a numerical Hessian. Its step is chosen
for each `id`, and the means (`center = TRUE`) have a step of their own.
Those of `effects` can still be 1 to 3 percent off with `ct = TRUE` and
extremely dense sampling (in a check, a few of the series with 640
observations per unit of time), less often with `center = TRUE`.

By default, the methods return the converged ids only (`all = TRUE`
returns every `id`, with `NA` for the others). Dropping the ids that did
not converge is not ignorable: they tend to be short series, series near
a unit root, and series with variances near zero. Report the proportion
of ids that converged and the reasons
([`converged()`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)
with `details = TRUE`), and try
[`Refit()`](https://jeksterslab.github.io/fitVARMxID/reference/Refit.md)
with more tries or another `seed` before dropping an `id`.

## Units

By default, each `id` is fitted in internal units: its observed
variables are divided by their standard deviation within the `id` and,
with `ct = TRUE`, its `time` by its median time interval (both rounded
to a power of 2). The model is the same model: only the optimizer works
with parameters near 1, so that the fit does not depend on the units of
the data or of time (minutes or hours, a 0 to 100 scale or a 1 to 7
scale).

In the units of the data: everything given to the function (`values`,
`lbound`, `ubound`) and everything the methods return
([`coef()`](https://rdrr.io/r/stats/coef.html),
[`vcov()`](https://rdrr.io/r/stats/vcov.html),
[`confint()`](https://rdrr.io/r/stats/confint.html),
[`summary()`](https://rdrr.io/r/base/summary.html),
[`plot()`](https://rdrr.io/r/graphics/plot.default.html), and `-2LL`).
In internal units: the OpenMx objects in `model` and `output`; `scale`
in the fit holds the units of each `id`. The default bounds apply in the
units the `id` is fitted in (see `lbound` and `ubound`).

`scale = FALSE` in
[`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)
fits each `id` in the units of the data, for example to read the OpenMx
models in these units.

Location is not rescaled: the data are not shifted. With
`center = FALSE` and means far from zero relative to the standard
deviations, use `center = TRUE` (in a check, a mean of 1000 standard
deviations did not converge with `center = FALSE`).

On scale equivariance in structural equation models, see Yuan et al.
(2024); on optimizers that report convergence at different solutions
when a variable is rescaled, Philipps et al. (2021); on the time scale
in continuous-time models, Driver et al. (2017). The article "Units of
the Data and of Time" on the package website
(<https://jeksterslab.github.io/fitVARMxID/articles/units.html>) gives
the conversions, an example, and a simulation.

## References

Ansley, C. F., & Kohn, R. (1986). A note on reparameterizing a vector
autoregressive moving average model to enforce stationarity. *Journal of
Statistical Computation and Simulation*, *24*(2), 99-106.
[doi:10.1080/00949658608810893](https://doi.org/10.1080/00949658608810893)

Driver, C. C., Oud, J. H. L., & Voelkle, M. C. (2017). Continuous time
structural equation modeling with R package ctsem. *Journal of
Statistical Software*, *77*(5), 1-35.
[doi:10.18637/jss.v077.i05](https://doi.org/10.18637/jss.v077.i05)

Hunter, M. D. (2018). State space modeling in an open source, modular,
structural equation modeling environment. *Structural Equation Modeling:
A Multidisciplinary Journal*, *25*(2), 307-324.
[doi:10.1080/10705511.2017.1369354](https://doi.org/10.1080/10705511.2017.1369354)

MacKinnon, J. G., & White, H. (1985). Some heteroskedasticity-consistent
covariance matrix estimators with improved finite sample properties.
*Journal of Econometrics*, *29*(3), 305-325.
[doi:10.1016/0304-4076(85)90158-7](https://doi.org/10.1016/0304-4076%2885%2990158-7)

Neale, M. C., Hunter, M. D., Pritikin, J. N., Zahery, M., Brick, T. R.,
Kirkpatrick, R. M., Estabrook, R., Bates, T. C., Maes, H. H., & Boker,
S. M. (2016). OpenMx 2.0: Extended structural equation and statistical
modeling. *Psychometrika*, *81*(2), 535-549.
[doi:10.1007/s11336-014-9435-8](https://doi.org/10.1007/s11336-014-9435-8)

Nicholls, D. F., & Pope, A. L. (1988). Bias in the estimation of
multivariate autoregressions. *Australian Journal of Statistics*,
*30A*(1), 296-309.
[doi:10.1111/j.1467-842x.1988.tb00484.x](https://doi.org/10.1111/j.1467-842x.1988.tb00484.x)

Philipps, V., Hejblum, B. P., Prague, M., Commenges, D., & Proust-Lima,
C. (2021). Robust and efficient optimization using a Marquardt-Levenberg
algorithm with R package marqLevAlg. *The R Journal*, *13*(2), 365-379.
[doi:10.32614/rj-2021-089](https://doi.org/10.32614/rj-2021-089)

Pope, A. L. (1990). Biases of estimators in multivariate non-Gaussian
autoregressions. *Journal of Time Series Analysis*, *11*(3), 249-258.
[doi:10.1111/j.1467-9892.1990.tb00056.x](https://doi.org/10.1111/j.1467-9892.1990.tb00056.x)

Yuan, K.-H., Ling, L., & Zhang, Z. (2024). Scale-invariance,
equivariance and dependency of structural equation models. *Structural
Equation Modeling: A Multidisciplinary Journal*, *31*(6), 1027-1042.
[doi:10.1080/10705511.2024.2353168](https://doi.org/10.1080/10705511.2024.2353168)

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
#>  3.681258e-03  3.389074e-03  3.316144e-01 -1.979121e-02  2.702384e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  5.392842e-01  9.953749e-04  6.210047e-05  9.263008e-04 
#> 
#> $`2`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0022590236 -0.0140464491  0.5466784931 -0.0201029608 -0.0487578583 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.2974501651  0.0007904391  0.0001392242  0.0010550295 
#> 
#> $`3`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0019925642 -0.0025230686  0.5281054819 -0.3325010284  0.0108537133 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.3614197841  0.0009432483 -0.0002017400  0.0011560434 
#> 
#> $`4`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -1.089171e-02  9.445019e-05  1.608442e-01 -1.218245e-01 -2.989187e-02 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  4.818154e-01  7.231707e-04  4.352509e-06  1.007466e-03 
#> 
#> $`5`
#>    alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]     beta[1,2] 
#> -0.0005130395  0.0018096495  0.2990566814  0.0348620014 -0.0801683253 
#>     beta[2,2]      psi[1,1]      psi[2,1]      psi[2,2] 
#>  0.4658898993  0.0009954749 -0.0001656666  0.0008606358 
#> 
vcov(fit)
#> $`1`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  1.041660e-05  6.396658e-07 -5.053294e-05  1.063786e-06
#> alpha[2,1]  6.396658e-07  9.500066e-06 -2.802433e-06 -4.336117e-05
#> beta[1,1]  -5.053294e-05 -2.802433e-06  8.857300e-03  5.018116e-04
#> beta[2,1]   1.063786e-06 -4.336117e-05  5.018116e-04  8.223095e-03
#> beta[1,2]  -4.234078e-05 -5.315725e-06 -6.329173e-04 -5.462444e-05
#> beta[2,2]  -2.535395e-06 -3.652816e-05 -3.587030e-05 -5.711791e-04
#> psi[1,1]    3.393221e-10  1.980751e-10 -6.467608e-08 -2.593937e-09
#> psi[2,1]    1.044096e-09  9.411933e-10 -1.373152e-08 -4.602648e-08
#> psi[2,2]    2.113766e-10  4.707723e-10 -2.248697e-09  7.694604e-10
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -4.234078e-05 -2.535395e-06  3.393221e-10  1.044096e-09
#> alpha[2,1] -5.315725e-06 -3.652816e-05  1.980751e-10  9.411933e-10
#> beta[1,1]  -6.329173e-04 -3.587030e-05 -6.467608e-08 -1.373152e-08
#> beta[2,1]  -5.462444e-05 -5.711791e-04 -2.593937e-09 -4.602648e-08
#> beta[1,2]   7.838887e-03  4.376555e-04 -2.149331e-09 -4.213945e-08
#> beta[2,2]   4.376555e-04  7.234986e-03  3.319222e-09  1.110835e-08
#> psi[1,1]   -2.149331e-09  3.319222e-09  1.981764e-08  1.237538e-09
#> psi[2,1]   -4.213945e-08  1.110835e-08  1.237538e-09  9.258390e-09
#> psi[2,2]   -6.434042e-09 -1.020235e-07  7.720206e-11  1.151395e-09
#>                 psi[2,2]
#> alpha[1,1]  2.113766e-10
#> alpha[2,1]  4.707723e-10
#> beta[1,1]  -2.248697e-09
#> beta[2,1]   7.694604e-10
#> beta[1,2]  -6.434042e-09
#> beta[2,2]  -1.020235e-07
#> psi[1,1]    7.720206e-11
#> psi[2,1]    1.151395e-09
#> psi[2,2]    1.716259e-08
#> 
#> $`2`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  1.032521e-05  1.895313e-06  4.490721e-06 -4.443322e-07
#> alpha[2,1]  1.895313e-06  1.388426e-05  4.920381e-07  3.214699e-06
#> beta[1,1]   4.490721e-06  4.920381e-07  7.020160e-03  1.240256e-03
#> beta[2,1]  -4.443322e-07  3.214699e-06  1.240256e-03  9.418386e-03
#> beta[1,2]   1.328073e-04  2.597334e-05 -7.462438e-04 -1.528442e-04
#> beta[2,2]   2.323196e-05  1.760430e-04 -1.318085e-04 -9.992958e-04
#> psi[1,1]   -1.468511e-10  2.920106e-10 -8.317417e-08 -4.759142e-09
#> psi[2,1]   -5.844235e-10  6.452922e-10 -1.540890e-09 -3.006150e-08
#> psi[2,2]   -1.357571e-10 -1.336112e-09 -2.307737e-10 -5.642125e-10
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1]  1.328073e-04  2.323196e-05 -1.468511e-10 -5.844235e-10
#> alpha[2,1]  2.597334e-05  1.760430e-04  2.920106e-10  6.452922e-10
#> beta[1,1]  -7.462438e-04 -1.318085e-04 -8.317417e-08 -1.540890e-09
#> beta[2,1]  -1.528442e-04 -9.992958e-04 -4.759142e-09 -3.006150e-08
#> beta[1,2]   6.909722e-03  1.212499e-03 -5.441130e-10 -4.177015e-08
#> beta[2,2]   1.212499e-03  9.204675e-03 -6.674902e-10 -4.393088e-09
#> psi[1,1]   -5.441130e-10 -6.674902e-10  1.249613e-08  2.199037e-09
#> psi[2,1]   -4.177015e-08 -4.393088e-09  2.199037e-09  8.528401e-09
#> psi[2,2]   -4.990564e-09 -6.170901e-08  3.880097e-10  2.938625e-09
#>                 psi[2,2]
#> alpha[1,1] -1.357571e-10
#> alpha[2,1] -1.336112e-09
#> beta[1,1]  -2.307737e-10
#> beta[2,1]  -5.642125e-10
#> beta[1,2]  -4.990564e-09
#> beta[2,2]  -6.170901e-08
#> psi[1,1]    3.880097e-10
#> psi[2,1]    2.938625e-09
#> psi[2,2]    2.226201e-08
#> 
#> $`3`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.428509e-06 -2.010191e-06  3.931342e-05 -8.901024e-06
#> alpha[2,1] -2.010191e-06  1.178478e-05 -1.526296e-05  5.685438e-05
#> beta[1,1]   3.931342e-05 -1.526296e-05  8.624543e-03 -1.818945e-03
#> beta[2,1]  -8.901024e-06  5.685438e-05 -1.818945e-03  1.025304e-02
#> beta[1,2]   2.713960e-05 -1.585640e-05  2.783360e-03 -5.998133e-04
#> beta[2,2]  -6.235064e-06  3.202402e-05 -6.214276e-04  3.312017e-03
#> psi[1,1]   -1.087314e-09  5.405835e-10 -8.825084e-08  6.928956e-08
#> psi[2,1]   -1.890678e-09 -3.577325e-09  1.363709e-07 -6.765291e-08
#> psi[2,2]    1.632552e-09  1.092674e-09 -8.094468e-08  6.967043e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1]  2.713960e-05 -6.235064e-06 -1.087314e-09 -1.890678e-09
#> alpha[2,1] -1.585640e-05  3.202402e-05  5.405835e-10 -3.577325e-09
#> beta[1,1]   2.783360e-03 -6.214276e-04 -8.825084e-08  1.363709e-07
#> beta[2,1]  -5.998133e-04  3.312017e-03  6.928956e-08 -6.765291e-08
#> beta[1,2]   6.799070e-03 -1.494257e-03 -1.226359e-08  2.840556e-08
#> beta[2,2]  -1.494257e-03  8.032976e-03  3.709879e-09  4.545070e-09
#> psi[1,1]   -1.226359e-08  3.709879e-09  1.776434e-08 -3.802226e-09
#> psi[2,1]    2.840556e-08  4.545070e-09 -3.802226e-09  1.136226e-08
#> psi[2,2]   -5.267501e-09 -7.606484e-08  8.295872e-10 -4.703108e-09
#>                 psi[2,2]
#> alpha[1,1]  1.632552e-09
#> alpha[2,1]  1.092674e-09
#> beta[1,1]  -8.094468e-08
#> beta[2,1]   6.967043e-09
#> beta[1,2]  -5.267501e-09
#> beta[2,2]  -7.606484e-08
#> psi[1,1]    8.295872e-10
#> psi[2,1]   -4.703108e-09
#> psi[2,2]    2.675899e-08
#> 
#> $`4`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.037921e-06  5.974108e-08  1.324657e-04 -9.176395e-07
#> alpha[2,1]  5.974108e-08  1.220640e-05  1.228137e-06  1.729149e-04
#> beta[1,1]   1.324657e-04  1.228137e-06  9.865937e-03  3.418340e-05
#> beta[2,1]  -9.176395e-07  1.729149e-04  3.418340e-05  1.342143e-02
#> beta[1,2]  -1.461560e-05  3.636250e-06  2.406001e-04 -2.775423e-05
#> beta[2,2]  -8.779245e-08 -2.074479e-05 -3.518374e-06  3.344289e-04
#> psi[1,1]   -1.135624e-10  5.657416e-10 -1.927521e-08  1.713953e-08
#> psi[2,1]    3.109513e-10 -2.320929e-09  6.775196e-09 -4.763081e-08
#> psi[2,2]   -3.237051e-10 -1.724467e-10 -6.772959e-09  3.731828e-10
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -1.461560e-05 -8.779245e-08 -1.135624e-10  3.109513e-10
#> alpha[2,1]  3.636250e-06 -2.074479e-05  5.657416e-10 -2.320929e-09
#> beta[1,1]   2.406001e-04 -3.518374e-06 -1.927521e-08  6.775196e-09
#> beta[2,1]  -2.775423e-05  3.344289e-04  1.713953e-08 -4.763081e-08
#> beta[1,2]   5.469967e-03  1.495985e-05  1.079479e-08 -6.118025e-08
#> beta[2,2]   1.495985e-05  7.419051e-03 -1.701655e-09  1.858642e-08
#> psi[1,1]    1.079479e-08 -1.701655e-09  1.045797e-08  6.374419e-11
#> psi[2,1]   -6.118025e-08  1.858642e-08  6.374419e-11  7.297128e-09
#> psi[2,2]   -7.497457e-09 -9.162034e-08  1.159421e-12  9.050842e-11
#>                 psi[2,2]
#> alpha[1,1] -3.237051e-10
#> alpha[2,1] -1.724467e-10
#> beta[1,1]  -6.772959e-09
#> beta[2,1]   3.731828e-10
#> beta[1,2]  -7.497457e-09
#> beta[2,2]  -9.162034e-08
#> psi[1,1]    1.159421e-12
#> psi[2,1]    9.050842e-11
#> psi[2,2]    2.030208e-08
#> 
#> $`5`
#>               alpha[1,1]    alpha[2,1]     beta[1,1]     beta[2,1]
#> alpha[1,1]  9.968765e-06 -1.649481e-06  3.243369e-06 -5.834360e-06
#> alpha[2,1] -1.649481e-06  8.582763e-06 -5.970010e-07  3.749463e-06
#> beta[1,1]   3.243369e-06 -5.970010e-07  9.208955e-03 -1.527446e-03
#> beta[2,1]  -5.834360e-06  3.749463e-06 -1.527446e-03  8.067446e-03
#> beta[1,2]  -2.883280e-05  4.309158e-06  1.910781e-03 -3.231549e-04
#> beta[2,2]   4.102748e-06 -2.945767e-05 -3.160643e-04  1.665061e-03
#> psi[1,1]   -1.882548e-10 -1.905602e-12 -6.112600e-08  1.077605e-08
#> psi[2,1]   -6.861821e-10 -2.632186e-10  1.336133e-08 -2.492199e-08
#> psi[2,2]    3.084245e-10  3.771478e-10 -6.415375e-10 -7.780185e-09
#>                beta[1,2]     beta[2,2]      psi[1,1]      psi[2,1]
#> alpha[1,1] -2.883280e-05  4.102748e-06 -1.882548e-10 -6.861821e-10
#> alpha[2,1]  4.309158e-06 -2.945767e-05 -1.905602e-12 -2.632186e-10
#> beta[1,1]   1.910781e-03 -3.160643e-04 -6.112600e-08  1.336133e-08
#> beta[2,1]  -3.231549e-04  1.665061e-03  1.077605e-08 -2.492199e-08
#> beta[1,2]   9.374542e-03 -1.546093e-03 -2.402870e-09 -2.717626e-08
#> beta[2,2]  -1.546093e-03  8.178012e-03  1.648020e-09  1.075498e-08
#> psi[1,1]   -2.402870e-09  1.648020e-09  1.981985e-08 -3.298357e-09
#> psi[2,1]   -2.717626e-08  1.075498e-08 -3.298357e-09  8.842392e-09
#> psi[2,2]    2.272046e-08 -8.224712e-08  5.500456e-10 -2.854522e-09
#>                 psi[2,2]
#> alpha[1,1]  3.084245e-10
#> alpha[2,1]  3.771478e-10
#> beta[1,1]  -6.415375e-10
#> beta[2,1]  -7.780185e-09
#> beta[1,2]   2.272046e-08
#> beta[2,2]  -8.224712e-08
#> psi[1,1]    5.500456e-10
#> psi[2,1]   -2.854522e-09
#> psi[2,2]    1.481453e-08
#> 
converged(fit)
#>    1    2    3    4    5 
#> TRUE TRUE TRUE TRUE TRUE 
confint(fit)
#> $`1`
#>                      est           se          z            p          2.5%
#> alpha[1,1]  3.681258e-03 3.227476e-03  1.1405998 2.540365e-01 -0.0026444779
#> alpha[2,1]  3.389074e-03 3.082218e-03  1.0995569 2.715252e-01 -0.0026519619
#> beta[1,1]   3.316144e-01 9.411323e-02  3.5235689 4.257764e-04  0.1471559055
#> beta[2,1]  -1.979121e-02 9.068128e-02 -0.2182502 8.272342e-01 -0.1975232571
#> beta[1,2]   2.702384e-02 8.853749e-02  0.3052249 7.601949e-01 -0.1465064496
#> beta[2,2]   5.392842e-01 8.505872e-02  6.3401398 2.295568e-10  0.3725721424
#> psi[1,1]    9.953749e-04 1.407751e-04  7.0706731 1.541840e-12  0.0007194607
#> psi[2,1]    6.210047e-05 9.622053e-05  0.6453973 5.186698e-01 -0.0001264883
#> psi[2,2]    9.263008e-04 1.310061e-04  7.0706717 1.541856e-12  0.0006695336
#>                   97.5%
#> alpha[1,1] 0.0100069938
#> alpha[2,1] 0.0094301092
#> beta[1,1]  0.5160729851
#> beta[2,1]  0.1579408399
#> beta[1,2]  0.2005541393
#> beta[2,2]  0.7059961924
#> psi[1,1]   0.0012712891
#> psi[2,1]   0.0002506892
#> psi[2,2]   0.0011830679
#> 
#> $`2`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0022590236 3.213286e-03 -0.7030259 4.820396e-01 -8.556949e-03
#> alpha[2,1] -0.0140464491 3.726159e-03 -3.7696856 1.634533e-04 -2.134959e-02
#> beta[1,1]   0.5466784931 8.378639e-02  6.5246690 6.815187e-11  3.824602e-01
#> beta[2,1]  -0.0201029608 9.704837e-02 -0.2071437 8.358976e-01 -2.103143e-01
#> beta[1,2]  -0.0487578583 8.312474e-02 -0.5865626 5.574975e-01 -2.116793e-01
#> beta[2,2]   0.2974501651 9.594100e-02  3.1003448 1.932955e-03  1.094093e-01
#> psi[1,1]    0.0007904391 1.117861e-04  7.0709957 1.538259e-12  5.713423e-04
#> psi[2,1]    0.0001392242 9.234934e-05  1.5075819 1.316616e-01 -4.177719e-05
#> psi[2,2]    0.0010550295 1.492046e-04  7.0710248 1.537937e-12  7.625938e-04
#>                    97.5%
#> alpha[1,1]  0.0040389020
#> alpha[2,1] -0.0067433111
#> beta[1,1]   0.7108968096
#> beta[2,1]   0.1701083452
#> beta[1,2]   0.1141636332
#> beta[2,2]   0.4854910615
#> psi[1,1]    0.0010095358
#> psi[2,1]    0.0003202256
#> psi[2,2]    0.0013474651
#> 
#> $`3`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0019925642 0.0030705878 -0.6489195 5.163904e-01 -0.0080108056
#> alpha[2,1] -0.0025230686 0.0034328962 -0.7349679 4.623590e-01 -0.0092514215
#> beta[1,1]   0.5281054819 0.0928684187  5.6865993 1.295941e-08  0.3460867259
#> beta[2,1]  -0.3325010284 0.1012572779 -3.2837247 1.024449e-03 -0.5309616463
#> beta[1,2]   0.0108537133 0.0824564733  0.1316296 8.952773e-01 -0.1507580047
#> beta[2,2]   0.3614197841 0.0896268714  4.0324936 5.518812e-05  0.1857543440
#> psi[1,1]    0.0009432483 0.0001332829  7.0770384 1.472678e-12  0.0006820186
#> psi[2,1]   -0.0002017400 0.0001065939 -1.8926035 5.841062e-02 -0.0004106601
#> psi[2,2]    0.0011560434 0.0001635818  7.0670678 1.582417e-12  0.0008354290
#>                    97.5%
#> alpha[1,1]  4.025677e-03
#> alpha[2,1]  4.205284e-03
#> beta[1,1]   7.101242e-01
#> beta[2,1]  -1.340404e-01
#> beta[1,2]   1.724654e-01
#> beta[2,2]   5.370852e-01
#> psi[1,1]    1.204478e-03
#> psi[2,1]    7.180218e-06
#> psi[2,2]    1.476658e-03
#> 
#> $`4`
#>                      est           se           z            p          2.5%
#> alpha[1,1] -1.089171e-02 3.006313e-03 -3.62294498 2.912678e-04 -0.0167839743
#> alpha[2,1]  9.445019e-05 3.493766e-03  0.02703392 9.784327e-01 -0.0067532050
#> beta[1,1]   1.608442e-01 9.932742e-02  1.61933349 1.053755e-01 -0.0338339489
#> beta[2,1]  -1.218245e-01 1.158509e-01 -1.05156303 2.930001e-01 -0.3488881472
#> beta[1,2]  -2.989187e-02 7.395923e-02 -0.40416690 6.860900e-01 -0.1748492925
#> beta[2,2]   4.818154e-01 8.613391e-02  5.59379501 2.221592e-08  0.3129960778
#> psi[1,1]    7.231707e-04 1.022642e-04  7.07159174 1.531665e-12  0.0005227365
#> psi[2,1]    4.352509e-06 8.542323e-05  0.05095229 9.593635e-01 -0.0001630739
#> psi[2,2]    1.007466e-03 1.424854e-04  7.07066378 1.541943e-12  0.0007281999
#>                    97.5%
#> alpha[1,1] -0.0049994421
#> alpha[2,1]  0.0069421053
#> beta[1,1]   0.3555223954
#> beta[2,1]   0.1052390784
#> beta[1,2]   0.1150655499
#> beta[2,2]   0.6506348040
#> psi[1,1]    0.0009236048
#> psi[2,1]    0.0001717790
#> psi[2,2]    0.0012867322
#> 
#> $`5`
#>                      est           se          z            p          2.5%
#> alpha[1,1] -0.0005130395 3.157335e-03 -0.1624913 8.709190e-01 -0.0067013027
#> alpha[2,1]  0.0018096495 2.929635e-03  0.6177047 5.367700e-01 -0.0039323303
#> beta[1,1]   0.2990566814 9.596330e-02  3.1163651 1.830954e-03  0.1109720705
#> beta[2,1]   0.0348620014 8.981896e-02  0.3881363 6.979152e-01 -0.1411799285
#> beta[1,2]  -0.0801683253 9.682222e-02 -0.8279951 4.076733e-01 -0.2699363839
#> beta[2,2]   0.4658898993 9.043236e-02  5.1518051 2.579910e-07  0.2886457293
#> psi[1,1]    0.0009954749 1.407830e-04  7.0709883 1.538341e-12  0.0007195453
#> psi[2,1]   -0.0001656666 9.403399e-05 -1.7617736 7.810755e-02 -0.0003499699
#> psi[2,2]    0.0008606358 1.217150e-04  7.0709131 1.539175e-12  0.0006220789
#>                   97.5%
#> alpha[1,1] 5.675224e-03
#> alpha[2,1] 7.551629e-03
#> beta[1,1]  4.871413e-01
#> beta[2,1]  2.109039e-01
#> beta[1,2]  1.095997e-01
#> beta[2,2]  6.431341e-01
#> psi[1,1]   1.271405e-03
#> psi[2,1]   1.863663e-05
#> psi[2,2]   1.099193e-03
#> 
plot(fit)









# }
```
