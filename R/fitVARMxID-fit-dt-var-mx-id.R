#' Fit the First-Order Vector Autoregressive Model by ID
#'
#' The function fits
#' the first-order vector autoregressive model
#' for each unit ID.
#'
#' @details
#' ## Measurement Model
#' By default, the measurement model is given by
#' \deqn{
#'   \boldsymbol{y}_{i, t}
#'   =
#'   \boldsymbol{\eta}_{i, t} .
#' }
#' However, the full measurement model can be parameterized as follows
#' \deqn{
#'   \boldsymbol{y}_{i, t}
#'   =
#'   \boldsymbol{\nu}_{i}
#'   +
#'   \boldsymbol{\Lambda}
#'   \boldsymbol{\eta}_{i, t}
#'   +
#'   \boldsymbol{\varepsilon}_{i, t},
#'   \quad
#'   \mathrm{with}
#'   \quad
#'   \boldsymbol{\varepsilon}_{i, t}
#'   \sim
#'   \mathcal{N}
#'   \left(
#'   \boldsymbol{0},
#'   \boldsymbol{\Theta}_{i}
#'   \right)
#' }
#' where
#' \eqn{\boldsymbol{y}_{i, t}},
#' \eqn{\boldsymbol{\eta}_{i, t}},
#' and
#' \eqn{\boldsymbol{\varepsilon}_{i, t}}
#' are random variables
#' and
#' \eqn{\boldsymbol{\nu}_{i}},
#' \eqn{\boldsymbol{\Lambda}},
#' and
#' \eqn{\boldsymbol{\Theta}_{i}}
#' are model parameters.
#' \eqn{\boldsymbol{y}_{i, t}}
#' represents a vector of observed random variables,
#' \eqn{\boldsymbol{\eta}_{i, t}}
#' a vector of latent random variables,
#' and
#' \eqn{\boldsymbol{\varepsilon}_{i, t}}
#' a vector of random measurement errors,
#' at time \eqn{t} and individual \eqn{i}.
#' \eqn{\boldsymbol{\nu}_{i}},
#' denotes a vector of intercepts (fixed to a null vector by default),
#' \eqn{\boldsymbol{\Lambda}}
#' a matrix of factor loadings,
#' and
#' \eqn{\boldsymbol{\Theta}_{i}}
#' the covariance matrix of
#' \eqn{\boldsymbol{\varepsilon}}.
#' In this model,
#' \eqn{\boldsymbol{\Lambda}} is an identity matrix and
#' \eqn{\boldsymbol{\Theta}_{i}} is zero (`error = "none"`, the default),
#' diagonal (`"diag"`), or symmetric (`"full"`).
#'
#' ## Discrete-Time Dynamic Structure
#' The dynamic structure is given by
#' \deqn{
#'   \boldsymbol{\eta}_{i, t}
#'   =
#'   \boldsymbol{\alpha}_{i}
#'   +
#'   \boldsymbol{\beta}_{i}
#'   \boldsymbol{\eta}_{i, t - 1}
#'   +
#'   \boldsymbol{\zeta}_{i, t},
#'   \quad
#'   \mathrm{with}
#'   \quad
#'   \boldsymbol{\zeta}_{i, t}
#'   \sim
#'   \mathcal{N}
#'   \left(
#'   \boldsymbol{0},
#'   \boldsymbol{\Psi}_{i}
#'   \right)
#' }
#' where
#' \eqn{\boldsymbol{\eta}_{i, t}},
#' \eqn{\boldsymbol{\eta}_{i, t - 1}},
#' and
#' \eqn{\boldsymbol{\zeta}_{i, t}}
#' are random variables,
#' and
#' \eqn{\boldsymbol{\alpha}_{i}},
#' \eqn{\boldsymbol{\beta}_{i}},
#' and
#' \eqn{\boldsymbol{\Psi}_{i}}
#' are model parameters.
#' Here,
#' \eqn{\boldsymbol{\eta}_{i, t}}
#' is a vector of latent variables
#' at time \eqn{t} and individual \eqn{i},
#' \eqn{\boldsymbol{\eta}_{i, t - 1}}
#' represents a vector of latent variables
#' at time \eqn{t - 1} and individual \eqn{i},
#' and
#' \eqn{\boldsymbol{\zeta}_{i, t}}
#' represents a vector of dynamic noise
#' at time \eqn{t} and individual \eqn{i}.
#' \eqn{\boldsymbol{\alpha}_{i}}
#' denotes a vector of intercepts,
#' \eqn{\boldsymbol{\beta}_{i}}
#' a matrix of autoregression
#' and cross regression coefficients,
#' and
#' \eqn{\boldsymbol{\Psi}_{i}}
#' the covariance matrix of
#' \eqn{\boldsymbol{\zeta}_{i, t}}.
#'
#' If `center = TRUE`, the dynamic structure is parameterized as follows
#' \deqn{
#'   \boldsymbol{\eta}_{i, t}
#'   =
#'   \boldsymbol{\mu}_{i}
#'   +
#'   \boldsymbol{\beta}_{i}
#'   \left(
#'     \boldsymbol{\eta}_{i, t - 1}
#'     -
#'     \boldsymbol{\mu}_{i}
#'   \right)
#'   +
#'   \boldsymbol{\zeta}_{i, t}
#' }
#' where \eqn{\boldsymbol{\mu}_{i}}
#' is equilibrium level of the latent state
#' toward which the system is pulled over time.
#'
#' ## Continuous-Time Dynamic Structure
#' The continuous-time parameterization, when `ct = TRUE`,
#' for the dynamic structure is given by
#' \deqn{
#'   \mathrm{d}
#'   \boldsymbol{\eta}_{i, t}
#'   =
#'   \left(
#'   \boldsymbol{\alpha}_{i}
#'   +
#'   \boldsymbol{\beta}_{i}
#'   \boldsymbol{\eta}_{i, t}
#'   \right)
#'   \mathrm{d} t
#'   +
#'   \boldsymbol{\Psi}_{i}^{\frac{1}{2}}
#'   \mathrm{d}
#'   \boldsymbol{W}_{i, t}
#' }
#' where \eqn{\boldsymbol{W}} is a Wiener process (Brownian motion)
#' and \eqn{\mathrm{d}\boldsymbol{W}} its increment,
#' which represents random fluctuations.
#'
#' If `center = TRUE`, the dynamic structure is parameterized as follows
#' \deqn{
#'   \mathrm{d}
#'   \boldsymbol{\eta}_{i, t}
#'   =
#'   \boldsymbol{\beta}_{i}
#'   \left(
#'     \boldsymbol{\eta}_{i, t}
#'     -
#'     \boldsymbol{\mu}_{i}
#'   \right)
#'   \mathrm{d} t
#'   +
#'   \boldsymbol{\Psi}_{i}^{\frac{1}{2}}
#'   \mathrm{d}
#'   \boldsymbol{W}_{i, t}
#' }
#'
#' ## Notation
#' The blocks of the arguments `free`, `values`, `lbound`, `ubound`,
#' and `equal`, their symbols, and their names in the output:
#' \tabular{lll}{
#'   **Block** \tab **Symbol** \tab **Output** \cr
#'   `setpoint` \tab \eqn{\boldsymbol{\mu}} \tab `mu[i,1]` \cr
#'   `intercept` \tab \eqn{\boldsymbol{\alpha}} \tab `alpha[i,1]` \cr
#'   `effects` \tab \eqn{\boldsymbol{\beta}} \tab `beta[i,j]`,
#'     from variable `j` to variable `i` \cr
#'   `noise` \tab \eqn{\boldsymbol{\Psi}} \tab `psi[i,j]` \cr
#'   `obs_intercept` \tab \eqn{\boldsymbol{\nu}} \tab `nu[i,1]` \cr
#'   `error` \tab \eqn{\boldsymbol{\Theta}} \tab `theta[i,j]` \cr
#'   `init_mean` \tab \eqn{\boldsymbol{\mu}_{0}} \tab not reported \cr
#'   `init_cov` \tab \eqn{\boldsymbol{\Sigma}_{0}} \tab not reported
#' }
#' [Parameters()] gives the block and the variables of each parameter.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param data Data frame.
#'   A data frame object of data for potentially
#'   multiple subjects that contain
#'   a column of subject ID numbers
#'   (i.e., an ID variable), and
#'   at least one column of observed values.
#'   The rows of each `id` must be in time order.
#'   In discrete time, consecutive rows are one time step apart:
#'   keep a missed occasion as a row with `NA`.
#'   The output has the ids in sorted order (`sort(unique(id))`).
#' @param observed Character vector.
#'   A vector of character strings
#'   of the names of the observed variables in the data.
#' @param id Character string.
#'   A character string of the name of the ID variable in the data.
#' @param time Character string.
#'   A character string of the name of the TIME variable in the data.
#'   Used when `ct = TRUE`.
#' @param ct Logical.
#'   If TRUE, fit a continuous-time vector autoregressive model.
#'   If FALSE, fit a discrete-time vector autoregressive model.
#' @param center Logical.
#'   If `TRUE`, use the mean-centered (mean-reverting) state equation.
#'   When `center = TRUE`, `intercept` is implied and the `setpoint` is
#'   estimated. When `center = FALSE`,
#'   `intercept` is estimated and `setpoint` is implied.
#' @param noise Character string.
#'   Structure of the `noise` block
#'   (\eqn{\boldsymbol{\Psi}}: the process noise covariance matrix in DT,
#'   the diffusion matrix in CT):
#'   `"full"` (the default), a symmetric matrix,
#'   or `"diag"`, a diagonal matrix.
#' @param error Character string.
#'   Structure of the `error` block
#'   (\eqn{\boldsymbol{\Theta}}: the measurement error covariance matrix):
#'   `"none"` (the default), fixed at zero (no measurement error),
#'   `"diag"`, a diagonal matrix, or `"full"`, a symmetric matrix.
#'   With `"diag"` or `"full"`, `error` is estimated.
#' @param initial Character string.
#'   The initial condition
#'   (`init_mean`, \eqn{\boldsymbol{\mu}_{0}},
#'   and `init_cov`, \eqn{\boldsymbol{\Sigma}_{0}}).
#'   `"stationary"` (the default): the mean and the covariance matrix
#'   implied by the stationary process.
#'   `"diffuse"`: a zero mean and a diagonal covariance matrix
#'   with 1000 times the variance of each observed variable
#'   within the `id`: wide enough not to inform the fit,
#'   in any units of the data, and not implied by the process
#'   (estimates outside the stationary region are then possible).
#'   `"values"`: fixed at `values$init_mean`
#'   (zero if `NULL`) and `values$init_cov`.
#'   The initial condition is an assumption, not an estimate:
#'   an `id` has one series, hence one first observation,
#'   which does not identify an initial mean and covariance matrix.
#'   They cannot be estimated
#'   (`initial = "free"` of earlier versions is an error),
#'   and `init_mean` and `init_cov` are blocks of `values` only.
#' @param free Named list by block.
#'   Which elements of each block are estimated.
#'   The blocks are
#'   `setpoint` (\eqn{\boldsymbol{\mu}}, with `center = TRUE`),
#'   `intercept` (\eqn{\boldsymbol{\alpha}}, with `center = FALSE`),
#'   `effects` (\eqn{\boldsymbol{\beta}}: the autoregressive and
#'   cross-lagged effects in DT, the drift matrix in CT),
#'   `noise` (\eqn{\boldsymbol{\Psi}}),
#'   `obs_intercept` (\eqn{\boldsymbol{\nu}}),
#'   and `error` (\eqn{\boldsymbol{\Theta}});
#'   see the notation table in Details.
#'   The initial condition
#'   (`init_mean`, \eqn{\boldsymbol{\mu}_{0}},
#'   and `init_cov`, \eqn{\boldsymbol{\Sigma}_{0}})
#'   is never estimated: see `initial`.
#'   Each element is `TRUE` or `FALSE` for the whole block,
#'   or a logical vector or matrix of the block's shape.
#'   `FALSE` fixes the block (or the element) at `values`.
#'   A block left out keeps its default:
#'   `setpoint`, `intercept`, `effects`, and `noise` are estimated,
#'   `obs_intercept` is fixed at zero,
#'   and `error` follows the argument `error`.
#'   For the covariance blocks (`noise`, `error`),
#'   `free` is a symmetric logical matrix:
#'   the diagonal frees the variances
#'   and the lower triangle the elements of the LDL factor.
#'   All free, diagonal, and all fixed are exact.
#'   A fixed off-diagonal element fixes the element of the LDL factor
#'   (at its value in `values`), not the covariance,
#'   unless the earlier variables are uncorrelated.
#' @param values Named list by block.
#'   Starting values of the free elements
#'   and values of the fixed elements.
#'   Mean blocks are vectors and `effects` is a matrix.
#'   With `initial = "values"`, `init_mean` and `init_cov`
#'   are the fixed initial mean and covariance matrix.
#'   Covariance blocks are covariance matrices
#'   (symmetric and positive definite).
#'   Each element can also be a list with one value per `id`,
#'   in the order of the sorted ids.
#'   Fixed elements are used exactly as given.
#'   Fixed `effects` that are not stable are an error
#'   with `initial = "stationary"` (the default) or `stable = TRUE`;
#'   free starting values are moved to a stable matrix.
#'   A block left out starts from the data (`start = "data"`)
#'   or from the defaults:
#'   zero for the mean blocks,
#'   a diagonal `effects` matrix with 0.001 (DT) or -0.1 (CT),
#'   and identity covariance matrices
#'   (an `effects` block fixed as a whole without a value is zero;
#'   to fix single elements, give their values here:
#'   an element of the diagonal of `effects` fixed without a value
#'   is an error).
#'   With `noise = "diag"` or `error = "diag"`,
#'   covariances in a block with fixed variances are an error,
#'   and those in starting values are ignored.
#' @param lbound,ubound Named lists by block.
#'   Lower and upper bounds of the free elements.
#'   Bounds given here are in the units of the data.
#'   For `effects`, the defaults are `-2.5` and `2.5` in DT;
#'   in CT, no lower bound and an upper bound of `-1e-10`
#'   on the diagonal.
#'   These defaults apply in the units the `id` is fitted in
#'   (see the section Units): by default,
#'   to the effects between variables in standard deviation units
#'   (in CT, per median time interval).
#'   For the covariance blocks, the bounds apply to the variances only
#'   (a vector, or a matrix with `NA` off the diagonal).
#'   The default upper bound of a variance is about 100 times
#'   the variance of its variable within the `id`
#'   (the standard deviation is rounded to a power of 2;
#'   for `noise` in CT, per median time interval),
#'   with `scale = TRUE` and with `scale = FALSE`.
#'   A bound of a variance must be greater than `1e-8`
#'   in the units the `id` is fitted in,
#'   since a free variance is always above it:
#'   with `scale = TRUE`, a lower bound at or below it is dropped,
#'   and an upper bound must be between `1e-8` and `700` there
#'   (the message gives the limit in the units of the data).
#'   They are exact for a diagonal block.
#'   For a symmetric block they apply to the diagonal of
#'   \eqn{\boldsymbol{D}} in \eqn{\boldsymbol{L} \boldsymbol{D}
#'   \boldsymbol{L}^{\prime}}, the variance of each variable given the
#'   variables before it, not to the variance itself:
#'   with \eqn{\boldsymbol{D}} an identity matrix and
#'   \eqn{L_{2, 1} = 1}, the variances are 1 and 2.
#'   The fit never moves a bound given here: an `id` whose estimate
#'   is at such a bound did not converge (`reason = "bounds"`),
#'   except for a variance at its lower bound.
#'   `method = "ols"` takes no bounds.
#' @param equal Named list by block.
#'   `equal$noise = TRUE` (or `error`)
#'   constrains the free variances of the block
#'   to be equal, estimated as a single shared parameter.
#'   In a symmetric block, the elements of \eqn{\boldsymbol{D}}
#'   are equal (see `lbound`), not the variances;
#'   use a diagonal block for equal variances.
#' @param stable Logical.
#'   If `TRUE`, every trial value of `effects` is stable
#'   (in discrete time, the eigenvalues of the transition matrix
#'   are inside the unit circle;
#'   in continuous time, the eigenvalues of the drift matrix
#'   have negative real parts),
#'   so the estimates are stable too.
#'   `effects` is then a function of other parameters:
#'   with every element free, the reparameterization of
#'   Ansley and Kohn (1986; discrete time)
#'   or the Lyapunov form \eqn{(-\boldsymbol{\Psi} / 2 + \boldsymbol{M})
#'   \boldsymbol{V}^{-1}}, with \eqn{\boldsymbol{V}} positive definite and
#'   \eqn{\boldsymbol{M}} skew-symmetric (continuous time);
#'   with a diagonal or triangular pattern in `free$effects`,
#'   the diagonal through \eqn{\tanh} (discrete time)
#'   or \eqn{-\mathrm{softplus}} (continuous time).
#'   Other patterns, `lbound$effects`, `ubound$effects`,
#'   and `method = "ols"` are errors.
#'   `coef()` and `vcov()` report `effects` as usual
#'   (standard errors by the delta method).
#'   With `initial = "stationary"` (the default),
#'   the estimates are already stable in practice:
#'   the stationary initial covariance keeps the likelihood
#'   inside the stable region.
#'   `stable = TRUE` matters with the other `initial` options.
#'   Default: `FALSE`.
#' @param se Character string.
#'   The sampling covariance matrix the methods use by default.
#'   `"model"` (the default): the inverse of the information matrix.
#'   `"small"`: for discrete-time models without measurement error,
#'   with `effects` and the `setpoint` (or `intercept`) free,
#'   the small-sample (HC3-type; MacKinnon and White, 1985)
#'   sandwich of the `intercept`/`setpoint`
#'   and `effects` blocks from the least squares regression of
#'   \eqn{\boldsymbol{y}_{t}} on \eqn{\boldsymbol{y}_{t - 1}}
#'   (the delta method for the `setpoint`);
#'   the other blocks use `"model"`,
#'   and the covariances between these estimates and those of `noise`,
#'   close to zero in the model-based matrix, are set to zero.
#'   For an `id` with fewer than \eqn{k + 2} pairs of complete rows,
#'   or with a pair that alone determines an estimate (leverage 1),
#'   these standard errors are `NA`, with one warning per call
#'   (`converged(fit, details = TRUE)$se_small`).
#'   In a simulation (2026; \eqn{k} = 2 and 3,
#'   \eqn{T} from 20 to 150), the model-based standard errors
#'   of `effects` were too small for short series
#'   (about .81 to .88 of the empirical standard deviation at
#'   \eqn{T = 20}), and the HC3-type ones were close
#'   (.98 to 1.08; Wald coverage .91 to .95).
#' @param bias_correct Logical.
#'   If `TRUE`, `coef()` returns `effects` corrected for the small-sample
#'   bias of the least squares estimate
#'   (Nicholls and Pope, 1988; Pope, 1990),
#'   evaluated at the least squares estimate.
#'   For the same models as `se = "small"`, which pairs with it.
#'   The correction is `NA` for an `id` whose estimate,
#'   or corrected estimate, is not stable
#'   (`converged(fit, details = TRUE)$bias_corrected`).
#'   In the simulation above, the correction removed
#'   50 to 100 percent of the bias at little cost in variance.
#'   With `se = "small"`, the standard errors of `effects`
#'   are those of the corrected estimate, slightly larger
#'   (for one variable, by \eqn{3 / T}):
#'   in a simulation (2026; \eqn{k} = 2 and 3, \eqn{T} from 20 to 150),
#'   they brought the Wald coverage closer to .95.
#'   This derivative holds `noise` fixed at its estimate:
#'   an approximation for more than one variable,
#'   since the correction also depends on `noise`,
#'   which is estimated from the same data
#'   (for one variable, `noise` cancels).
#'   With `method = "ml"`, the correction is that of the least squares
#'   estimate, applied to the maximum likelihood estimate.
#'   The coverage above includes these approximations.
#'   With `se = "model"`, they are those of the uncorrected estimate.
#'   Default: `FALSE`.
#' @param method Character string.
#'   If `"ml"` (the default),
#'   fit the state space model by maximum likelihood
#'   with the Kalman filter in OpenMx.
#'   If `"ols"`, estimate the discrete-time model without measurement error
#'   in closed form:
#'   the least squares regression of \eqn{\boldsymbol{y}_{t}}
#'   on \eqn{\boldsymbol{y}_{t - 1}}
#'   (iterated feasible generalized least squares
#'   when elements of `effects` are fixed),
#'   which is maximum likelihood conditional on the first observation.
#'   Only pairs of rows \eqn{t} and \eqn{t - 1}
#'   complete on every observed variable are used;
#'   with missing data, `method = "ml"`, which uses partially observed rows,
#'   is recommended.
#'   `method = "ols"` supports `ct = FALSE`, `error = "none"`,
#'   `initial = "stationary"` or `"diffuse"` (neither is used),
#'   a fixed `obs_intercept`,
#'   `setpoint` or `intercept` free or fixed as a whole,
#'   free or fixed elements of `effects`,
#'   and a free `noise` (full or diagonal);
#'   other options stop with an error.
#'   The sampling covariance matrix is the inverse of the conditional
#'   information matrix (the delta method for `setpoint`);
#'   with `se = "small"`,
#'   the small-sample (HC3-type) sandwich.
#'   An `id` is reported as not converged
#'   when it has fewer than \eqn{k + 2} pairs of complete rows,
#'   when `noise` is singular,
#'   or when the generalized least squares iterations do not settle.
#'   An `effects` estimate that is not stable is reported with a warning.
#'   The -2 log-likelihood (`-2LL`) is conditional
#'   and not comparable with that of `method = "ml"`.
#'   `coef()`, `vcov()`, `confint()`, `summary()`, and `plot()`
#'   work as with `method = "ml"`.
#' @param start Character string.
#'   Starting values of the free parameters
#'   of the blocks not given in `values`.
#'   If `"data"` (the default),
#'   each `id` starts from estimates computed from its own data:
#'   the least squares regression of \eqn{\boldsymbol{y}_{t}}
#'   on \eqn{\boldsymbol{y}_{t - 1}} over pairs of complete rows
#'   for `effects`, `intercept`, and `noise`,
#'   the person means for `setpoint`,
#'   corrected Yule-Walker estimates when `error` is estimated,
#'   and, when `ct = TRUE`, the drift matrix and diffusion matrix
#'   implied by these estimates and the mean time interval.
#'   Starting values are projected to the stable region
#'   and kept inside the bounds.
#'   An `id` with fewer than \eqn{k + 2} pairs of complete rows,
#'   where \eqn{k} is the number of observed variables,
#'   uses the default starting values.
#'   The fit starts with [OpenMx::mxRun()],
#'   followed, only if needed, by a short [OpenMx::mxTryHard()]
#'   and the rescue passes
#'   (see [FitVARMxIDControl()]).
#'   A fit that ends at a boundary solution skips the rescue passes:
#'   a parameter sits at a bound that is not an allowed one
#'   and that the rescue passes cannot widen
#'   (a bound from `lbound` or `ubound`, for example),
#'   its gradient points out of the admissible region,
#'   and the gradient of every other parameter is below `1e-2`.
#'   With `ct = TRUE`, this is typically a drift diagonal
#'   at its upper bound (`-1e-10`): the data look non-stationary.
#'   Such an `id` is reported as not converged
#'   (`fitting$boundary` is `TRUE`);
#'   its estimates are the constrained maximum,
#'   and its standard errors are not valid.
#'   If `"default"`,
#'   every `id` starts from the same default values
#'   (see `values`)
#'   and the fit starts with [OpenMx::mxTryHard()],
#'   as in fitVARMxID 1.0.6 and earlier.
#'   Values given in `values` are never replaced.
#' @param control List.
#'   Fitting options from [FitVARMxIDControl()]
#'   (`seed`, `tries_explore`, `tries_local`, `max_attempts`,
#'   `rescue`, `silent`, `ncores`, `scale`).
#' @param ... Not used: any argument here is an error.
#'   For an argument of fitVARMxID 1.0
#'   (`beta_free`, `psi_diag`, `psi_d_values`, `robust`, `seed`, ...),
#'   removed in 1.1.0, the error names its replacement.
#'
#' @return Returns an object of class `varmxid` which is
#'   a list with the following elements:
#'   \describe{
#'     \item{call}{Function call.}
#'     \item{args}{List of function arguments.}
#'     \item{fun}{Function used ("FitVARMxID").}
#'     \item{model}{A list of generated OpenMx models.}
#'     \item{output}{A list of fitted OpenMx models
#'         (`method = "ml"`), or a list per `id`
#'         with the estimates (`coef`), the sampling covariance matrices
#'         (`vcov`, `vcov_robust`), the conditional -2 log-likelihood
#'         (`m2ll`), the number of pairs of complete rows (`n`),
#'         whether `effects` is stable (`stable`),
#'         whether the `id` converged (`converged`),
#'         and the time in seconds (`seconds`) (`method = "ols"`).
#'         With `method = "ml"`, the OpenMx models are in internal units
#'         (see the section Units): use the methods.}
#'     \item{converged}{A logical vector indicating converged cases.}
#'     \item{se}{The `se` of the fit, the default of the methods.}
#'     \item{bias_correct}{The `bias_correct` of the fit.}
#'     \item{small}{With `se = "small"`, the list of small-sample
#'         sampling covariance matrices of the converged ids.}
#'     \item{bias}{With `bias_correct = TRUE`, the list of bias matrices
#'         of `effects` of the converged ids.}
#'     \item{fitting}{A data frame with one row per `id`:
#'         `step`, the fitting pass that ended the fit
#'         (`"run"`, `"tryhard"`, `"rescue1"`, `"rescue2"`,
#'         `"restart"`, `"peer"`, or `"optimizer"`;
#'         see `start` and [FitVARMxIDControl()];
#'         `"ols"` for `method = "ols"`;
#'         `"skipped"` for an `id` that was not fitted),
#'         `criterion`, the test that accepted the fit
#'         (`"gradient"`: the largest absolute gradient is below
#'         `1e-2`; `"newton"`: the Newton decrement,
#'         twice the improvement in `-2LL` that a Newton step
#'         would still make, is below `1e-4`;
#'         `NA` if the fit did not converge or for `method = "ols"`),
#'         `boundary`, `TRUE` if the fit did not converge because it
#'         ended at a boundary solution (see `start`),
#'         and `seconds`, the time spent fitting the `id`.}
#'     \item{diagnostics}{A data frame with one row per `id`
#'         (see [converged()] with `details = TRUE`):
#'         the data, the fit, the estimates, and, for an `id`
#'         that did not converge, the `reason`
#'         (`"data"`, `"error"`, `"status"`, `"hessian"`, `"bounds"`,
#'         or `"gradient"`) and a `message`.}
#'     \item{scale}{The units each `id` was fitted in
#'         (see the section Units):
#'         `observed`, a matrix with one row per `id` and one column
#'         per observed variable, and `time`, one value per `id`.
#'         All are 1 with `scale = FALSE` and `method = "ols"`.}
#'   }
#'
#' @section Convergence and failed ids:
#' An `id` has converged when the optimizer status is 0,
#' the gradient (or the Newton step) meets its criterion,
#' the Hessian is positive definite
#' (so that the sampling covariance matrix exists),
#' and no estimate sits at a bound that is not allowed
#' (a variance at its lower bound is allowed).
#' The model of an `id` is never changed to make it converge:
#' only the fitting effort (starting values, tries, optimizer) is.
#'
#' Before fitting, an `id` is skipped (`reason = "data"`)
#' when it has fewer than \eqn{k + 2} time points
#' complete on every observed variable,
#' an observed variable that is constant or all missing,
#' an infinite value,
#' or, with `ct = TRUE`, a missing, infinite, duplicated,
#' or decreasing `time`.
#' Rows with a missing `id` are not used (with a warning).
#' An error while building or fitting one `id`
#' marks that `id` (`reason = "error"`); the other ids are fitted.
#' One warning at the end of the call gives the number of ids
#' that did not converge, by reason,
#' and one the number of converged ids with a variance at its
#' lower bound (about zero; its standard error is not usable,
#' and a Wald test of a zero variance is not valid).
#' Another warning gives the number of converged ids
#' with a variance estimated near zero (`var_near_zero`).
#'
#' `var_near_zero` in [converged()] with `details = TRUE`
#' names the variances of `noise` and `error`
#' estimated at or below `1e-4` times the variance of their variable
#' in the data (the flag does not depend on the units),
#' and a matrix whose correlation matrix has a smallest eigenvalue
#' at or below `1e-4`
#' (`"theta (near singular)"`: correlations of about -1 or 1).
#' `psi_eigen_min` and `theta_eigen_min` are the smallest eigenvalues
#' of the covariance matrices, in the units of the data.
#' If such a variance, or eigenvalue, is in fact zero,
#' the standard errors of that `id`,
#' also those of `effects` and of the other variances,
#' are too small, since they treat the variance as known:
#' in a simulation (2026), the coverage of the 95 percent
#' Wald intervals was .33 to .61 for these ids
#' and .94 to .97 for the others;
#' with a near singular `error`, .51 to .97.
#' A fit with a variance near zero that has free covariances
#' runs once more from a positive variance (`step = "restart"`),
#' since the optimizer can stop there when a better solution exists;
#' the better fit is kept.
#' The same holds for any free variance that stops near zero
#' while the likelihood still improves as the variance grows:
#' there the gradient of its parameter is close to zero,
#' so the optimizer does not move it (for example,
#' from a starting value of the `error` variance near zero).
#' Such an `id` still counts as converged.
#' The restart looks for a variance at or below `1e-4`
#' in the units of the data: if the variables have a small scale
#' (variances near `1e-4`), rescale them first.
#'
#' The standard errors come from a numerical Hessian.
#' Its step is chosen for each `id`, and the means (`center = TRUE`)
#' have a step of their own.
#' Those of `effects` can still be 1 to 3 percent off
#' with `ct = TRUE` and extremely dense sampling
#' (in a check, a few of the series
#' with 640 observations per unit of time),
#' less often with `center = TRUE`.
#'
#' By default, the methods return the converged ids only
#' (`all = TRUE` returns every `id`, with `NA` for the others).
#' Dropping the ids that did not converge is not ignorable:
#' they tend to be short series,
#' series near a unit root, and series with variances near zero.
#' Report the proportion of ids that converged and the reasons
#' ([converged()] with `details = TRUE`),
#' and try [Refit()] with more tries or another `seed`
#' before dropping an `id`.
#'
#' @section Units:
#' By default, each `id` is fitted in internal units:
#' its observed variables are divided by their standard deviation
#' within the `id` and, with `ct = TRUE`, its `time` by its median
#' time interval (both rounded to a power of 2).
#' The model is the same model:
#' only the optimizer works with parameters near 1,
#' so that the fit does not depend on the units of the data or of time
#' (minutes or hours, a 0 to 100 scale or a 1 to 7 scale).
#'
#' In the units of the data:
#' everything given to the function (`values`, `lbound`, `ubound`)
#' and everything the methods return
#' (`coef()`, `vcov()`, `confint()`, `summary()`, `plot()`,
#' and `-2LL`).
#' In internal units: the OpenMx objects in `model` and `output`;
#' `scale` in the fit holds the units of each `id`.
#' The default bounds apply in the units the `id` is fitted in
#' (see `lbound` and `ubound`).
#'
#' `scale = FALSE` in [FitVARMxIDControl()] fits each `id`
#' in the units of the data, for example to read the OpenMx models
#' in these units.
#'
#' Location is not rescaled: the data are not shifted.
#' With `center = FALSE` and means far from zero
#' relative to the standard deviations, use `center = TRUE`
#' (in a check, a mean of 1000 standard deviations
#' did not converge with `center = FALSE`).
#'
#' On scale equivariance in structural equation models,
#' see Yuan et al. (2024);
#' on optimizers that report convergence at different solutions
#' when a variable is rescaled, Philipps et al. (2021);
#' on the time scale in continuous-time models, Driver et al. (2017).
#' The article "Units of the Data and of Time" on the package website
#' (<https://jeksterslab.github.io/fitVARMxID/articles/units.html>)
#' gives the conversions, an example, and a simulation.
#'
#' @examples
#' \donttest{
#' # Generate data using the simStateSpace package-------------------------
#' library(simStateSpace)
#' set.seed(42)
#' n <- 5
#' time <- 100
#' p <- 2
#' alpha <- rep(x = 0, times = p)
#' beta <- 0.50 * diag(p)
#' psi <- 0.001 * diag(p)
#' psi_l <- t(chol(psi))
#' mu0 <- SSMMeanEta(
#'   beta = beta,
#'   alpha = alpha
#' )
#' sigma0 <- SSMCovEta(
#'   beta = beta,
#'   psi = psi
#' )
#' sigma0_l <- t(chol(sigma0))
#' sim <- SimSSMVARFixed(
#'   n = n,
#'   time = time,
#'   mu0 = mu0,
#'   sigma0_l = sigma0_l,
#'   alpha = alpha,
#'   beta = beta,
#'   psi_l = psi_l
#' )
#' data <- as.data.frame(sim)
#'
#' # Fit the model---------------------------------------------------------
#' # center = TRUE
#' library(fitVARMxID)
#' fit <- FitVARMxID(
#'   data = data,
#'   observed = paste0("y", seq_len(p)),
#'   id = "id",
#'   center = TRUE
#' )
#' print(fit)
#' summary(fit)
#' coef(fit)
#' vcov(fit)
#' converged(fit)
#' confint(fit)
#' plot(fit)
#'
#' # Fit the model---------------------------------------------------------
#' # center = FALSE
#' library(fitVARMxID)
#' fit <- FitVARMxID(
#'   data = data,
#'   observed = paste0("y", seq_len(p)),
#'   id = "id",
#'   center = FALSE
#' )
#' print(fit)
#' summary(fit)
#' coef(fit)
#' vcov(fit)
#' converged(fit)
#' confint(fit)
#' plot(fit)
#' }
#'
#' @references
#' Ansley, C. F., & Kohn, R. (1986).
#' A note on reparameterizing a vector autoregressive moving average model
#' to enforce stationarity.
#' *Journal of Statistical Computation and Simulation*,
#' *24*(2), 99-106.
#' \doi{10.1080/00949658608810893}
#'
#' Driver, C. C., Oud, J. H. L., & Voelkle, M. C. (2017).
#' Continuous time structural equation modeling
#' with R package ctsem.
#' *Journal of Statistical Software*,
#' *77*(5), 1-35.
#' \doi{10.18637/jss.v077.i05}
#'
#' Hunter, M. D. (2018).
#' State space modeling in an open source, modular,
#' structural equation modeling environment.
#' *Structural Equation Modeling: A Multidisciplinary Journal*,
#' *25*(2), 307-324.
#' \doi{10.1080/10705511.2017.1369354}
#'
#' MacKinnon, J. G., & White, H. (1985).
#' Some heteroskedasticity-consistent covariance matrix estimators
#' with improved finite sample properties.
#' *Journal of Econometrics*,
#' *29*(3), 305-325.
#' \doi{10.1016/0304-4076(85)90158-7}
#'
#' Neale, M. C., Hunter, M. D., Pritikin, J. N.,
#' Zahery, M., Brick, T. R., Kirkpatrick, R. M., Estabrook, R.,
#' Bates, T. C., Maes, H. H., & Boker, S. M. (2016).
#' OpenMx 2.0: Extended structural equation and statistical modeling.
#' *Psychometrika*,
#' *81*(2), 535-549.
#' \doi{10.1007/s11336-014-9435-8}
#'
#' Nicholls, D. F., & Pope, A. L. (1988).
#' Bias in the estimation of multivariate autoregressions.
#' *Australian Journal of Statistics*,
#' *30A*(1), 296-309.
#' \doi{10.1111/j.1467-842x.1988.tb00484.x}
#'
#' Philipps, V., Hejblum, B. P., Prague, M., Commenges, D.,
#' & Proust-Lima, C. (2021).
#' Robust and efficient optimization using
#' a Marquardt-Levenberg algorithm with R package marqLevAlg.
#' *The R Journal*,
#' *13*(2), 365-379.
#' \doi{10.32614/rj-2021-089}
#'
#' Pope, A. L. (1990).
#' Biases of estimators in multivariate non-Gaussian autoregressions.
#' *Journal of Time Series Analysis*,
#' *11*(3), 249-258.
#' \doi{10.1111/j.1467-9892.1990.tb00056.x}
#'
#' Yuan, K.-H., Ling, L., & Zhang, Z. (2024).
#' Scale-invariance, equivariance and dependency
#' of structural equation models.
#' *Structural Equation Modeling: A Multidisciplinary Journal*,
#' *31*(6), 1027-1042.
#' \doi{10.1080/10705511.2024.2353168}
#'
#' @family VAR Functions
#' @keywords fitVARMxID fit
#' @import OpenMx
#' @importFrom stats coef vcov
#' @export
FitVARMxID <- function(data,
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
                       ...) {
  .CheckOpenMx()
  noise <- match.arg(arg = noise)
  error <- match.arg(arg = error)
  .CheckFitVARMxIDInitial(
    initial = initial
  )
  initial <- match.arg(arg = initial)
  method <- match.arg(arg = method)
  start <- match.arg(arg = start)
  prepared <- .FitVARMxIDArgs(
    data = data,
    observed = observed,
    id = id,
    time = time,
    ct = ct,
    center = center,
    noise = noise,
    error = error,
    initial = initial,
    free = free,
    values = values,
    lbound = lbound,
    ubound = ubound,
    equal = equal,
    stable = stable,
    method = method,
    start = start,
    se = se,
    bias_correct = bias_correct,
    control = control,
    dots = list(...)
  )
  args <- prepared$args
  se <- prepared$se
  output <- do.call(
    what = .FitVARMxID,
    args = args
  )
  out <- list(
    call = match.call(),
    args = args,
    fun = "FitVARMxID",
    model = output$model,
    output = output$fit,
    converged = output$converged,
    se = se,
    fitting = output$fitting,
    diagnostics = output$diagnostics,
    scale = args$scale[c("observed", "time")]
  )
  class(x = out) <- c(
    "varmxid",
    class(x = out)
  )
  .FitVARMxIDFinish(
    object = out,
    bias_correct = prepared$bias_correct
  )
}
