# Units of the Data and of Time

## The Question

The same series can be recorded in minutes or in hours, on a 0 to 100
scale or on a 1 to 7 scale. The model is the same model in every unit:
the estimates, the standard errors, and the likelihood of one unit
follow exactly from those of another (Cudeck, 1989; Yuan et al., 2024).
The optimizer is not the same in every unit: it can stop at different
solutions, and report convergence at each, when one variable is
multiplied by 0.1 or by 10 (Philipps et al., 2021), and users of
continuous-time models are advised to choose the time scale, and to
center and standardize the data, by hand (Driver et al., 2017).
[`FitVARMxID()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)
does this for the user: by default, each `id` is fitted in internal
units, and everything is reported in the units of the data.

## The Conversions

Let the data be multiplied by c_j (variable j), and, in continuous time,
`time` by d. Element (i, j) of each block changes by the factor in the
table; n_j is the number of observed values of variable j.

| Block | Discrete time | Continuous time |
|:---|:---|:---|
| `setpoint` (\boldsymbol{\mu}) | c_i | c_i |
| `intercept` | c_i | c_i / d |
| `effects` (\boldsymbol{\beta}) | c_i / c_j | c_i / (c_j d) |
| `noise` (\boldsymbol{\Psi}) | c_i c_j | c_i c_j / d |
| `error` (\boldsymbol{\Theta}) | c_i c_j | c_i c_j |
| `-2LL` | + 2 \sum_j n_j \log c_j | + 2 \sum_j n_j \log c_j |

A standard error changes by the factor of its estimate. A change of the
unit of time alone does not change `-2LL`. In discrete time the unit of
time is the interval between rows, so there is no d.

## An Example

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`simStateSpace`](https://github.com/jeksterslab/simStateSpace)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`OpenMx`](https://openmx.ssri.psu.edu/)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`fitVARMxID`](https://github.com/jeksterslab/fitVARMxID)`)`

### Discrete Time: Data Times 100

One series of 200 time points from a model with two variables.

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``42``)`\
`k`` ``<-`` ``2`\
`beta`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`  data ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.5``, ``0.2``, ``0.0``, ``0.4``)``,`\
`  nrow ``=`` ``k`\
`)`\
`psi`` ``<-`` ``0.5`` ``*`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``k``)`\
`sim`` ``<-`` `[`SimSSMVARFixed`](https://jeksterslab.github.io/simStateSpace//reference/SimSSMVARFixed.html)`(`\
`  n ``=`` ``1``,`\
`  time ``=`` ``200``,`\
`  mu0 ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``0``, times ``=`` ``k``)``,`\
`  sigma0_l ``=`` `[`t`](https://rdrr.io/r/base/t.html)`(`[`chol`](https://rdrr.io/r/base/chol.html)`(`[`SSMCovEta`](https://jeksterslab.github.io/simStateSpace//reference/SSMCovEta.html)`(``beta ``=`` ``beta``, psi ``=`` ``psi``)``)``)``,`\
`  alpha ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``0``, times ``=`` ``k``)``,`\
`  beta ``=`` ``beta``,`\
`  psi_l ``=`` `[`t`](https://rdrr.io/r/base/t.html)`(`[`chol`](https://rdrr.io/r/base/chol.html)`(``psi``)``)`\
`)`\
`data_1`` ``<-`` `[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html)`(``sim``)`\
`data_100`` ``<-`` ``data_1`\
`data_100``$``y1`` ``<-`` ``100`` ``*`` ``data_100``$``y1`\
`data_100``$``y2`` ``<-`` ``100`` ``*`` ``data_100``$``y2`

\
`Fit`` ``<-`` ``function``(``data``, ``scale`` ``=`` ``TRUE``)`` ``{`\
`  `[`FitVARMxID`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)`(`\
`    data ``=`` ``data``,`\
`    observed ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"y1"``, ``"y2"``)``,`\
`    id ``=`` ``"id"``,`\
`    center ``=`` ``TRUE``,`\
`    control ``=`` `[`FitVARMxIDControl`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)`(`\
`      ncores ``=`` ``1``,`\
`      scale ``=`` ``scale`\
`    ``)`\
`  ``)`\
`}`\
`fit_1`` ``<-`` ``Fit``(``data ``=`` ``data_1``)`\
`fit_100`` ``<-`` ``Fit``(``data ``=`` ``data_100``)`

The units each fit used (the standard deviations within the `id`,
rounded to a power of 2):

\
`fit_1``$``scale``$``observed`\
`#>   y1 y2`\
`#> 1  1  1`\
`fit_100``$``scale``$``observed`\
`#>   y1 y2`\
`#> 1 64 64`

The factors of the table, with c_1 = c_2 = 100: 100 for the set-point, 1
for the effects, and 100^2 for the noise.

\
`factor_dt`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`  `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``100``, times ``=`` ``2``)``,`\
`  `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``1``, times ``=`` ``4``)``,`\
`  `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``100``^``2``, times ``=`` ``3``)`\
`)`\
`est_1`` ``<-`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``fit_1``)``[[``1``]``]`\
`est_100`` ``<-`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``fit_100``)``[[``1``]``]`` ``/`` ``factor_dt`\
`se_1`` ``<-`` `[`vcov`](https://rdrr.io/r/stats/vcov.html)`(``fit_1``, sqrt ``=`` ``TRUE``)``[[``1``]``]`\
`se_100`` ``<-`` `[`vcov`](https://rdrr.io/r/stats/vcov.html)`(``fit_100``, sqrt ``=`` ``TRUE``)``[[``1``]``]`` ``/`` ``factor_dt`\
[`round`](https://rdrr.io/r/base/Round.html)`(`\
`  x ``=`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`    est_1 ``=`` ``est_1``,`\
`    est_100 ``=`` ``est_100``,`\
`    se_1 ``=`` ``se_1``,`\
`    se_100 ``=`` ``se_100`\
`  ``)``,`\
`  digits ``=`` ``4`\
`)`\
`#>             est_1 est_100   se_1 se_100`\
`#> mu[1,1]    0.0314  0.0314 0.0876 0.0876`\
`#> mu[2,1]   -0.1120 -0.1120 0.0935 0.0935`\
`#> beta[1,1]  0.4377  0.4377 0.0648 0.0648`\
`#> beta[2,1]  0.1972  0.1972 0.0702 0.0702`\
`#> beta[1,2]  0.0419  0.0419 0.0597 0.0597`\
`#> beta[2,2]  0.3874  0.3874 0.0646 0.0646`\
`#> psi[1,1]   0.4552  0.4552 0.0455 0.0455`\
`#> psi[2,1]   0.0611  0.0611 0.0350 0.0350`\
`#> psi[2,2]   0.5312  0.5312 0.0531 0.0531`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`\
`  `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``est_1`` ``-`` ``est_100``)``)`` ``<`` ``1e-4``,`\
`  `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``se_1`` ``-`` ``se_100``)``)`` ``<`` ``1e-4`\
`)`

`-2LL` differs by 2 \sum_j n_j \log c_j:

\
`Details`` ``<-`` ``function``(``fit``)`` ``{`\
`  `[`converged`](https://jeksterslab.github.io/fitVARMxID/reference/converged.md)`(``fit``, details ``=`` ``TRUE``)``[`\
`    ,`\
`    `[`c`](https://rdrr.io/r/base/c.html)`(``"converged"``, ``"step"``, ``"minus2ll"``, ``"seconds"``)`\
`  ``]`\
`}`\
`details_1`` ``<-`` ``Details``(``fit ``=`` ``fit_1``)`\
`details_100`` ``<-`` ``Details``(``fit ``=`` ``fit_100``)`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(``data_1 ``=`` ``details_1``, data_100 ``=`` ``details_100``)`\
`#>          converged step  minus2ll seconds`\
`#> data_1        TRUE  run  848.5401   0.177`\
`#> data_100      TRUE  run 4532.6762   0.199`\
`details_100``$``minus2ll`` ``-`` ``details_1``$``minus2ll`\
`#> [1] 3684.136`\
`2`` ``*`` ``2`` ``*`` ``200`` ``*`` `[`log`](https://rdrr.io/r/base/Log.html)`(``100``)`\
`#> [1] 3684.136`

### Continuous Time: Hours and Minutes

One series of 200 observations, with `time` in hours, and the same
series with `time` in minutes (d = 60).

\
[`set.seed`](https://rdrr.io/r/base/Random.html)`(``42``)`\
`phi`` ``<-`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(`\
`  data ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``0.4``, ``0.2``, ``0.0``, ``-``0.5``)``,`\
`  nrow ``=`` ``k`\
`)`\
`sigma`` ``<-`` ``0.5`` ``*`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``k``)`\
`sim`` ``<-`` `[`SimSSMLinSDEFixed`](https://jeksterslab.github.io/simStateSpace//reference/SimSSMLinSDEFixed.html)`(`\
`  n ``=`` ``1``,`\
`  time ``=`` ``200``,`\
`  delta_t ``=`` ``0.5``,`\
`  mu0 ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``0``, times ``=`` ``k``)``,`\
`  sigma0_l ``=`` `[`t`](https://rdrr.io/r/base/t.html)`(`[`chol`](https://rdrr.io/r/base/chol.html)`(`[`LinSDECovEta`](https://jeksterslab.github.io/simStateSpace//reference/LinSDECovEta.html)`(``phi ``=`` ``phi``, sigma ``=`` ``sigma``)``)``)``,`\
`  iota ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``0``, times ``=`` ``k``)``,`\
`  phi ``=`` ``phi``,`\
`  sigma_l ``=`` `[`t`](https://rdrr.io/r/base/t.html)`(`[`chol`](https://rdrr.io/r/base/chol.html)`(``sigma``)``)``,`\
`  nu ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``0``, times ``=`` ``k``)``,`\
`  lambda ``=`` `[`diag`](https://rdrr.io/r/base/diag.html)`(``k``)``,`\
`  theta_l ``=`` `[`matrix`](https://rdrr.io/r/base/matrix.html)`(``data ``=`` ``0``, nrow ``=`` ``k``, ncol ``=`` ``k``)`\
`)`\
`data_hours`` ``<-`` `[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html)`(``sim``)`\
`data_minutes`` ``<-`` ``data_hours`\
`data_minutes``$``time`` ``<-`` ``60`` ``*`` ``data_minutes``$``time`

\
`FitCT`` ``<-`` ``function``(``data``, ``scale`` ``=`` ``TRUE``)`` ``{`\
`  `[`FitVARMxID`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md)`(`\
`    data ``=`` ``data``,`\
`    observed ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"y1"``, ``"y2"``)``,`\
`    id ``=`` ``"id"``,`\
`    ct ``=`` ``TRUE``,`\
`    time ``=`` ``"time"``,`\
`    center ``=`` ``TRUE``,`\
`    control ``=`` `[`FitVARMxIDControl`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md)`(`\
`      ncores ``=`` ``1``,`\
`      scale ``=`` ``scale`\
`    ``)`\
`  ``)`\
`}`\
`fit_hours`` ``<-`` ``FitCT``(``data ``=`` ``data_hours``)`\
`fit_minutes`` ``<-`` ``FitCT``(``data ``=`` ``data_minutes``)`

The unit of time each fit used (the median time interval, rounded to a
power of 2):

\
`fit_hours``$``scale``$``time`\
`#>   1 `\
`#> 0.5`\
`fit_minutes``$``scale``$``time`\
`#>  1 `\
`#> 32`

The factors of the table, with d = 60: 1 for the set-point, and 1 / 60
for the effects and the noise.

\
`factor_ct`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(`\
`  `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``1``, times ``=`` ``2``)``,`\
`  `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``1`` ``/`` ``60``, times ``=`` ``4``)``,`\
`  `[`rep`](https://rdrr.io/r/base/rep.html)`(``x ``=`` ``1`` ``/`` ``60``, times ``=`` ``3``)`\
`)`\
`est_hours`` ``<-`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``fit_hours``)``[[``1``]``]`\
`est_minutes`` ``<-`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``fit_minutes``)``[[``1``]``]`` ``/`` ``factor_ct`\
`se_hours`` ``<-`` `[`vcov`](https://rdrr.io/r/stats/vcov.html)`(``fit_hours``, sqrt ``=`` ``TRUE``)``[[``1``]``]`\
`se_minutes`` ``<-`` `[`vcov`](https://rdrr.io/r/stats/vcov.html)`(``fit_minutes``, sqrt ``=`` ``TRUE``)``[[``1``]``]`` ``/`` ``factor_ct`\
[`round`](https://rdrr.io/r/base/Round.html)`(`\
`  x ``=`` `[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`    est_hours ``=`` ``est_hours``,`\
`    est_minutes ``=`` ``est_minutes``,`\
`    se_hours ``=`` ``se_hours``,`\
`    se_minutes ``=`` ``se_minutes`\
`  ``)``,`\
`  digits ``=`` ``4`\
`)`\
`#>           est_hours est_minutes se_hours se_minutes`\
`#> mu[1,1]     -0.3388     -0.3388   0.1746     0.1746`\
`#> mu[2,1]     -0.5078     -0.5078   0.1966     0.1966`\
`#> beta[1,1]   -0.3389     -0.3389   0.0902     0.0902`\
`#> beta[2,1]    0.1503      0.1503   0.1009     0.1009`\
`#> beta[1,2]   -0.0889     -0.0889   0.0798     0.0798`\
`#> beta[2,2]   -0.3397     -0.3397   0.0882     0.0882`\
`#> psi[1,1]     0.4159      0.4159   0.0454     0.0454`\
`#> psi[2,1]    -0.0082     -0.0082   0.0353     0.0353`\
`#> psi[2,2]     0.5043      0.5043   0.0549     0.0549`\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(`\
`  `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``est_hours`` ``-`` ``est_minutes``)``)`` ``<`` ``1e-4``,`\
`  `[`max`](https://rdrr.io/r/base/Extremes.html)`(`[`abs`](https://rdrr.io/r/base/MathFun.html)`(``se_hours`` ``-`` ``se_minutes``)``)`` ``<`` ``1e-4`\
`)`\
`details_hours`` ``<-`` ``Details``(``fit ``=`` ``fit_hours``)`\
`details_minutes`` ``<-`` ``Details``(``fit ``=`` ``fit_minutes``)`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(``hours ``=`` ``details_hours``, minutes ``=`` ``details_minutes``)`\
`#>         converged step minus2ll seconds`\
`#> hours        TRUE  run 481.9931   0.409`\
`#> minutes      TRUE  run 481.9931   0.410`

## `scale = FALSE`

With `scale = FALSE` in
[`FitVARMxIDControl()`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxIDControl.md),
each `id` is fitted in the units of the data. The same two series in the
second unit:

\
`Try`` ``<-`` ``function``(``expr``)`` ``{`\
`  ``out`` ``<-`` `[`tryCatch`](https://rdrr.io/r/base/conditions.html)`(`\
`    expr ``=`` ``Details``(``fit ``=`` ``expr``)``,`\
`    error ``=`` ``function``(``e``)`` ``{`\
`      `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`        converged ``=`` ``FALSE``,`\
`        step ``=`` ``"error"``,`\
`        minus2ll ``=`` ``NA_real_``,`\
`        seconds ``=`` ``NA_real_`\
`      ``)`\
`    ``}`\
`  ``)`\
`  ``out`\
`}`\
[`rbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  data_100 ``=`` ``Try``(``expr ``=`` ``Fit``(``data ``=`` ``data_100``, scale ``=`` ``FALSE``)``)``,`\
`  minutes ``=`` ``Try``(``expr ``=`` ``FitCT``(``data ``=`` ``data_minutes``, scale ``=`` ``FALSE``)``)`\
`)`\
`#>          converged step  minus2ll seconds`\
`#> data_100      TRUE  run 4532.6771   0.220`\
`#> minutes       TRUE  run  481.9931   0.509`

These units are mild. The simulation below shows where a fit in the
units of the data fails or takes minutes.

## The Simulation

Each of 200 series per model was written in 8 units and fitted with
`scale = TRUE` (`scaled`) and with `scale = FALSE` (`data`): a
discrete-time model (`dt-units`, 200 time points), a discrete-time model
with measurement error (`dt-error-units`, 1000 time points), and a
continuous-time model (`ct-units`, 200 observations). A fit is usable
when it converged with the `-2LL` and the standard errors of the
reference fit at unit scale, after conversion. A fit was stopped at 300
seconds.

| Model | Unit | `scaled`: usable % | seconds | `data`: usable % | seconds |
|:---|:---|---:|---:|---:|---:|
| dt-units | data x 0.001 | 100 | 0.424 | 100.0 | 0.752 |
|  | data x 0.03 | 100 | 0.422 | 100.0 | 0.418 |
|  | x 1 | 100 | 0.420 | 100.0 | 0.419 |
|  | data x 30 | 100 | 0.419 | 100.0 | 0.500 |
|  | data x 100 | 100 | 0.418 | 99.0 | 0.453 |
|  | data x 1000 | 100 | 0.417 | 0.0 | 12.200 |
|  | y1 x 30 | 100 | 0.422 | 99.5 | 5.820 |
|  | y1 x 1000 | 100 | 0.420 | 0.0 | 26.600 |
| dt-error-units | data x 0.001 | 100 | 1.710 | 90.0 | 4.390 |
|  | data x 0.03 | 100 | 1.680 | 100.0 | 1.690 |
|  | x 1 | 100 | 1.680 | 100.0 | 1.660 |
|  | data x 30 | 100 | 1.620 | 99.0 | 2.840 |
|  | data x 100 | 100 | 1.640 | 20.0 | 48.400 |
|  | data x 1000 | 100 | 1.640 | 0.0 | 115.000 |
|  | y1 x 30 | 100 | 1.660 | 3.0 | 135.000 |
|  | y1 x 1000 | 100 | 1.650 | 0.0 | 105.000 |
| ct-units | time x 0.001 | 100 | 0.737 | 100.0 | 1.580 |
|  | time x 1/60 | 100 | 0.731 | 100.0 | 1.000 |
|  | x 1 | 100 | 0.729 | 100.0 | 0.727 |
|  | time x 24 | 100 | 0.733 | 100.0 | 0.872 |
|  | time x 60 | 100 | 0.733 | 100.0 | 0.886 |
|  | time x 1440 | 100 | 0.735 | 51.5 | 2.730 |
|  | time x 3600 | 100 | 0.742 | 33.0 | 107.000 |
|  | time x 60, data x 100 | 100 | 0.751 | 100.0 | 1.370 |

Usable fits (%) and median seconds, 200 series per row. {.table}

With `scale = TRUE` the answer does not depend on the units: the same
series are usable in all 24 units, in about the time of the fit at unit
scale. With `scale = FALSE` the fit is usable near unit scale, and often
fails or takes minutes when the data are 100 to 1000 times larger, when
one variable is 30 times larger than the other, or when a time unit is
1440 or more. We know of no earlier study of the units of the data and
of time for these models: this simulation is the evidence for the
default.

## What Is Not Rescaled

Location is not rescaled: the data are not shifted. With
`center = FALSE` and means far from zero relative to the standard
deviations, use `center = TRUE`. The OpenMx objects in `model` and
`output` of the fit are in internal units; `scale` in the fit holds the
units of each `id`. See the section Units of
[`help(FitVARMxID)`](https://jeksterslab.github.io/fitVARMxID/reference/FitVARMxID.md).

## References

Cudeck, R. (1989). Analysis of correlation matrices using covariance
structure models. *Psychological Bulletin*, *105*(2), 317–327.
<https://doi.org/10.1037/0033-2909.105.2.317>

Driver, C. C., Oud, J. H. L., & Voelkle, M. C. (2017). Continuous time
structural equation modeling with R package ctsem. *Journal of
Statistical Software*, *77*(5). <https://doi.org/10.18637/jss.v077.i05>

Philipps, V., Hejblum, B. P., Prague, M., Commenges, D., & Proust-Lima,
C. (2021). Robust and efficient optimization using a Marquardt-Levenberg
algorithm with R package marqLevAlg. *The R Journal*, *13*(2), 365–379.
<https://doi.org/10.32614/rj-2021-089>

Yuan, K.-H., Ling, L., & Zhang, Z. (2024). Scale-invariance,
equivariance and dependency of structural equation models. *Structural
Equation Modeling: A Multidisciplinary Journal*, *31*(6), 1027–1042.
<https://doi.org/10.1080/10705511.2024.2353168>
