# Check Model Convergence

Determines whether each fitted OpenMx model in a `varmxid` object meets
convergence criteria based on (a) acceptable optimizer status and
gradient size, (b) a positive-definite Hessian, and (c) parameters not
being at their bounds.

## Usage

``` r
converged(object, ...)

# S3 method for class 'varmxid'
converged(object, prop = FALSE, details = FALSE, ...)
```

## Arguments

- object:

  A fit object.

- ...:

  Passed to and/or used by methods.

- prop:

  Logical. If `prop = FALSE`, a named logical vector indicating, for
  each individual fit, whether the convergence criteria are met. If
  `prop = TRUE`, the proportion of cases that converged.

- details:

  Logical. If `details = TRUE`, the diagnostics of every id
  (`object$diagnostics`; see
  [`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md))
  instead.

## Value

For the `varmxid` method: If `prop = FALSE`, a named logical vector
indicating, for each individual fit, whether the convergence criteria
are met. If `prop = TRUE`, the proportion of cases that converged. If
`details = TRUE`, a data frame with one row per id: the `id` and the
number of observed variables (`k`), the data (`n_time`, `n_complete`),
the fit (`status_code`, `minus2ll`, `max_abs_grad`, `hessian_pd`,
`vcov_eigen_ratio`, `admissible`), the estimates (`at_bounds`,
`var_at_bound`, `var_near_zero`, `psi_eigen_min`, `theta_eigen_min`,
`stationary`), the fitting (`step`, `criterion`, `boundary`, `seconds`),
and the outcome (`reason`, `message`, `converged`); with `se = "small"`
or `bias_correct = TRUE`, also `se_small` and `bias_corrected`: whether
these are available.

## Author

Ivan Jacob Agaloos Pesigan
