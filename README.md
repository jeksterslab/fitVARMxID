fitVARMxID
================
Ivan Jacob Agaloos Pesigan
2026-12-28

<!-- README.md is generated from .setup/readme/README.Rmd. Please edit that file -->

<!-- badges: start -->
[![CRAN Status](https://www.r-pkg.org/badges/version/fitVARMxID)](https://cran.r-project.org/package=fitVARMxID)
[![R-Universe Status](https://jeksterslab.r-universe.dev/badges/fitVARMxID)](https://jeksterslab.r-universe.dev)
[![pages-build-deployment](https://github.com/jeksterslab/fitVARMxID/actions/workflows/pages/pages-build-deployment/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/pages/pages-build-deployment)
[![codecov](https://codecov.io/gh/jeksterslab/fitVARMxID/branch/main/graph/badge.svg?token=KVLUET3DJ6)](https://codecov.io/gh/jeksterslab/fitVARMxID)
[![Make Project (make all)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/make-all.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/make-all.yml)
[![Make Project](https://github.com/jeksterslab/fitVARMxID/actions/workflows/make.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/make.yml)
[![R-CMD-check-full](https://github.com/jeksterslab/fitVARMxID/actions/workflows/check-full.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/check-full.yml)
[![R-CMD-check-oldrel](https://github.com/jeksterslab/fitVARMxID/actions/workflows/check-oldrel.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/check-oldrel.yml)
[![R-CMD-check-standard](https://github.com/jeksterslab/fitVARMxID/actions/workflows/check-standard.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/check-standard.yml)
[![Compile LaTeX](https://github.com/jeksterslab/fitVARMxID/actions/workflows/latex.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/latex.yml)
[![Lint R Package](https://github.com/jeksterslab/fitVARMxID/actions/workflows/lint.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/lint.yml)
[![Non-ASCII Check](https://github.com/jeksterslab/fitVARMxID/actions/workflows/non-ascii-check.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/non-ascii-check.yml)
[![Package Website (GitHub Pages)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/pkgdown-gh-pages.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/pkgdown-gh-pages.yml)
[![rhub 1 (essential)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/rhub-1-essential.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/rhub-1-essential.yml)
[![rhub 2 (memory)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/rhub-2-memory.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/rhub-2-memory.yml)
[![rhub 3 (numerics), review only](https://github.com/jeksterslab/fitVARMxID/actions/workflows/rhub-3-numerics.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/rhub-3-numerics.yml)
[![rhub 4 (compilers), review only](https://github.com/jeksterslab/fitVARMxID/actions/workflows/rhub-4-compilers.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/rhub-4-compilers.yml)
[![Shell Check](https://github.com/jeksterslab/fitVARMxID/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/shellcheck.yml)
[![Source Code](https://github.com/jeksterslab/fitVARMxID/actions/workflows/source.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/source.yml)
[![R Package Test Coverage](https://github.com/jeksterslab/fitVARMxID/actions/workflows/test-coverage.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/test-coverage.yml)
<!-- badges: end -->

## Description

Fit the vector autoregressive model for multiple individuals using the
`OpenMx` package.

## Installation

You can install the CRAN release of `fitVARMxID` with:

``` r
install.packages("fitVARMxID")
```

You can install the development version of `fitVARMxID` from
[GitHub](https://github.com/jeksterslab/fitVARMxID) with:

``` r
if (!require("pak")) install.packages("pak")
pak::pkg_install("jeksterslab/fitVARMxID")
```

## Example

Fit a discrete-time first-order vector autoregressive model to each
person. The data have one row per person and occasion, in time order.

``` r
library(fitVARMxID)
set.seed(42)
sim <- simStateSpace::SimSSMVARFixed(
  n = 5,
  time = 100,
  mu0 = c(0, 0),
  sigma0_l = diag(2),
  alpha = c(0, 0),
  beta = matrix(data = c(0.5, 0.2, 0, 0.4), nrow = 2),
  psi_l = diag(2)
)
data <- as.data.frame(sim)
fit <- FitVARMxID(
  data = data,
  observed = c("y1", "y2"),
  id = "id",
  control = FitVARMxIDControl(seed = 42)
)
converged(fit, details = TRUE)
summary(fit, means = TRUE)
```

The estimates and their sampling covariance matrices, by id, are what a
second-stage model (such as a meta-analysis) needs. `Parameters()` says
which variables each parameter refers to.

``` r
ok <- converged(fit)
y <- coef(fit, noise = FALSE)
v <- vcov(fit, noise = FALSE)
identical(names(y), names(ok)[ok])
Parameters(fit)
```

With `ct = TRUE` and `time`, the model is in continuous time.

The fit does not depend on the units of the data or of time (minutes or
hours, a 0 to 100 scale or a 1 to 7 scale): each person is fitted in
internal units, and the estimates, the standard errors, and `-2LL` are
reported in the units of the data. An id that does not converge does not
stop the call: `converged(fit, details = TRUE)` gives the reason, and
`Refit()` fits chosen ids again.

## More Information

See [GitHub Pages](https://jeksterslab.github.io/fitVARMxID) for package
documentation, and its articles for worked examples in discrete and
continuous time and for the units of the data and of time.

## References

<div id="refs" class="references csl-bib-body hanging-indent"
data-entry-spacing="0" data-line-spacing="2">

<div id="ref-Hunter-2018" class="csl-entry">

Hunter, M. D. (2018). State space modeling in an open source, modular,
structural equation modeling environment. *Structural Equation Modeling:
A Multidisciplinary Journal*, *25*(2), 307–324.
<https://doi.org/10.1080/10705511.2017.1369354>

</div>

<div id="ref-Neale-Hunter-Pritikin-etal-2016" class="csl-entry">

Neale, M. C., Hunter, M. D., Pritikin, J. N., Zahery, M., Brick, T. R.,
Kirkpatrick, R. M., Estabrook, R., Bates, T. C., Maes, H. H., & Boker,
S. M. (2016). OpenMx 2.0: Extended structural equation and statistical
modeling. *Psychometrika*, *81*(2), 535–549.
<https://doi.org/10.1007/s11336-014-9435-8>

</div>

<div id="ref-RCoreTeam-2026" class="csl-entry">

R Core Team. (2026). *R: A language and environment for statistical
computing*. R Foundation for Statistical Computing.
<https://www.R-project.org/>

</div>

</div>
