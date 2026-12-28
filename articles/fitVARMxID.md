# fitVARMxID: Fit the Vector Autoregressive Model for Multiple Individuals

[![CRAN
Status](https://www.r-pkg.org/badges/version/fitVARMxID)](https://cran.r-project.org/package=fitVARMxID)
[![R-Universe
Status](https://jeksterslab.r-universe.dev/badges/fitVARMxID)](https://jeksterslab.r-universe.dev)
[![Make
Project](https://github.com/jeksterslab/fitVARMxID/actions/workflows/make.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/make.yml)
[![R-CMD-check-standard](https://github.com/jeksterslab/fitVARMxID/actions/workflows/check-standard.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/check-standard.yml)
[![R-CMD-check-oldrel](https://github.com/jeksterslab/fitVARMxID/actions/workflows/check-oldrel.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/check-oldrel.yml)
[![R Package Test
Coverage](https://github.com/jeksterslab/fitVARMxID/actions/workflows/test-coverage.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/test-coverage.yml)
[![Lint R
Package](https://github.com/jeksterslab/fitVARMxID/actions/workflows/lint.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/lint.yml)
[![Package Website (GitHub
Pages)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/pkgdown-gh-pages.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/pkgdown-gh-pages.yml)
[![Compile
LaTeX](https://github.com/jeksterslab/fitVARMxID/actions/workflows/latex.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/latex.yml)
[![Shell
Check](https://github.com/jeksterslab/fitVARMxID/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/shellcheck.yml)
[![pages-build-deployment](https://github.com/jeksterslab/fitVARMxID/actions/workflows/pages/pages-build-deployment/badge.svg)](https://github.com/jeksterslab/fitVARMxID/actions/workflows/pages/pages-build-deployment)
[![codecov](https://codecov.io/gh/jeksterslab/fitVARMxID/branch/main/graph/badge.svg?token=KVLUET3DJ6)](https://codecov.io/gh/jeksterslab/fitVARMxID)

## Description

Fit the vector autoregressive model for multiple individuals using the
`OpenMx` package.

## Installation

You can install the CRAN release of `fitVARMxID` with:

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"fitVARMxID"``)`

You can install the development version of `fitVARMxID` from
[GitHub](https://github.com/jeksterslab/fitVARMxID) with:

\
`if`` ``(``!`[`require`](https://rdrr.io/r/base/library.html)`(`[`"pak"`](https://pak.r-lib.org/)`)``)`` `[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"pak"``)`\
`pak``::`[`pkg_install`](https://pak.r-lib.org/reference/pkg_install.html)`(``"jeksterslab/fitVARMxID"``)`

## Example

Fit a discrete-time first-order vector autoregressive model to each
person. The data have one row per person and occasion, in time order.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`fitVARMxID`](https://github.com/jeksterslab/fitVARMxID)`)`\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``42``)`\
`sim`` ``<-`` ``simStateSpace``::`[`SimSSMVARFixed`](https://jeksterslab.github.io/simStateSpace//reference/SimSSMVARFixed.html)`(`\
`  n ``=`` ``5``,`\
`  time ``=`` ``100``,`\
`  mu0 ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``0``)``,`\
`  sigma0_l ``=`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``2``)``,`\
`  alpha ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``0``)``,`\
`  beta ``=`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``data ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.5``, ``0.2``, ``0``, ``0.4``)``, nrow ``=`` ``2``)``,`\
`  psi_l ``=`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``2``)`\
`)`\
`data`` ``<-`` `[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html)`(``sim``)`\
`fit`` ``<-`` `[`FitVARMxID`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)`(`\
`  data ``=`` ``data``,`\
`  observed ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"y1"``, ``"y2"``)``,`\
`  id ``=`` ``"id"``,`\
`  control ``=`` `[`FitVARMxIDControl`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)`(``seed ``=`` ``42``)`\
`)`\
[`converged`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)`(``fit``, details ``=`` ``TRUE``)`\
[`summary`](https://rdrr.io/r/base/summary.html)`(``fit``, means ``=`` ``TRUE``)`

The estimates and their sampling covariance matrices, by id, are what a
second-stage model (such as a meta-analysis) needs.
[`Parameters()`](https://jeksterslab.github.io/fitVARMxID/reference/Parameters.md)
says which variables each parameter refers to.

\
`ok`` ``<-`` `[`converged`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)`(``fit``)`\
`y`` ``<-`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``fit``, noise ``=`` ``FALSE``)`\
`v`` ``<-`` `[`vcov`](https://rdrr.io/r/stats/vcov.html)`(``fit``, noise ``=`` ``FALSE``)`\
[`identical`](https://rdrr.io/r/base/identical.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``y``)``, `[`names`](https://rdrr.io/r/base/names.html)`(``ok``)``[``ok``]``)`\
[`Parameters`](https://jeksterslab.github.io/fitVARMxID/reference/Parameters.md)`(``fit``)`

With `ct = TRUE` and `time`, the model is in continuous time.

## More Information

See [GitHub Pages](https://jeksterslab.github.io/fitVARMxID) for package
documentation.

## References

Hunter, M. D. (2018). State space modeling in an open source, modular,
structural equation modeling environment. *Structural Equation Modeling:
A Multidisciplinary Journal*, *25*(2), 307–324.
<https://doi.org/10.1080/10705511.2017.1369354>

Neale, M. C., Hunter, M. D., Pritikin, J. N., Zahery, M., Brick, T. R.,
Kirkpatrick, R. M., Estabrook, R., Bates, T. C., Maes, H. H., & Boker,
S. M. (2016). OpenMx 2.0: Extended structural equation and statistical
modeling. *Psychometrika*, *81*(2), 535–549.
<https://doi.org/10.1007/s11336-014-9435-8>

R Core Team. (2026). *R: A language and environment for statistical
computing*. R Foundation for Statistical Computing.
<https://www.R-project.org/>
