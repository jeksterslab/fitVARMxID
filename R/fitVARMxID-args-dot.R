.FitVARMxIDArgs <- function(data,
                            observed,
                            id,
                            time,
                            ct,
                            center,
                            noise,
                            error,
                            initial,
                            free,
                            values,
                            lbound,
                            ubound,
                            equal,
                            stable,
                            method,
                            start,
                            se,
                            bias_correct,
                            control,
                            dots) {
  # the arguments of FitVARMxID() and FitVARMxIDSave() as the internal
  # Greek arguments of .FitVARMxID(), once per call (before the per-id
  # dispatch); `dots`: the arguments caught in `...`, all errors
  if (length(x = dots) > 0) {
    .CheckFitVARMxIDDots(
      dots = dots,
      removed = .FitVARMxIDRemoved()
    )
  }
  .CheckFitVARMxIDArgs(
    data = data,
    observed = observed,
    id = id,
    time = time,
    ct = ct,
    center = center
  )
  data <- .FitVARMxIDData(
    data = data,
    id = id
  )
  .CheckFitVARMxIDRobust(
    se = se
  )
  se <- match.arg(
    arg = se,
    choices = c("model", "small")
  )
  flag <- is.logical(x = stable) && length(x = stable) == 1 &&
    !is.na(x = stable)
  if (!flag) {
    stop(
      "`stable` must be `TRUE` or `FALSE`."
    )
  }
  if (stable) {
    if (identical(x = method, y = "ols")) {
      stop(
        "`stable = TRUE` needs `method = \"ml\"`."
      )
    }
    if (!is.null(x = lbound$effects) || !is.null(x = ubound$effects)) {
      stop(
        "`stable = TRUE` keeps `effects` stable without bounds: ",
        "leave `lbound$effects` and `ubound$effects` out."
      )
    }
  }
  if (identical(x = method, y = "ols")) {
    bounds <- c(unlist(x = lbound), unlist(x = ubound))
    if (any(!is.na(x = bounds))) {
      stop(
        "`method = \"ols\"` has a closed form without bounds: ",
        "leave `lbound` and `ubound` out, or use `method = \"ml\"`."
      )
    }
    if (identical(x = initial, y = "values")) {
      stop(
        "`method = \"ols\"` conditions on the first observation: ",
        "`initial = \"values\"` needs `method = \"ml\"`."
      )
    }
  }
  if (isTRUE(x = ct) && is.null(x = time)) {
    stop(
      "Argument `time` cannot be `NULL` if `ct = TRUE`."
    )
  }
  .CheckFitVARMxIDControl(
    control = control
  )
  # the units of each id, once per call: the model is fitted in them
  # (`scale`), and the default bounds of the variances follow them;
  # the closed form of `method = "ols"` does not need them
  scale <- .FitVARMxIDScale(
    data = data,
    observed = observed,
    id = id,
    time = time,
    ct = ct,
    equal = equal,
    on = control$scale && !identical(x = method, y = "ols"),
    bound = !identical(x = method, y = "ols")
  )
  # translate once per call, before the per-id dispatch
  internal <- .FitVARMxIDBlocks(
    k = length(x = observed),
    center = center,
    noise = noise,
    error = error,
    initial = initial,
    free = free,
    values = values,
    lbound = lbound,
    ubound = ubound,
    equal = equal,
    scale = scale
  )
  .CheckFitVARMxIDPerID(
    internal = internal,
    n = length(x = unique(x = data[[id]][!is.na(x = data[[id]])])),
    k = length(x = observed)
  )
  if (
    stable && isTRUE(x = internal$psi_fixed) &&
      is.null(x = internal$psi_d_values)
  ) {
    stop(
      "`stable = TRUE` needs a positive definite `noise`: ",
      "free it, or fix it with `values$noise`."
    )
  }
  .CheckFitVARMxIDFixedEffects(
    internal = internal,
    k = length(x = observed)
  )
  flag <- is.logical(x = bias_correct) && length(x = bias_correct) == 1 &&
    !is.na(x = bias_correct)
  if (!flag) {
    stop(
      "`bias_correct` must be `TRUE` or `FALSE`."
    )
  }
  if (identical(x = se, y = "small")) {
    .CheckFitVARMxIDSmall(
      internal = internal,
      ct = ct,
      center = center,
      what = "`se = \"small\"`"
    )
  }
  if (bias_correct) {
    .CheckFitVARMxIDSmall(
      internal = internal,
      ct = ct,
      center = center,
      what = "`bias_correct = TRUE`"
    )
  }
  if (isTRUE(x = center)) {
    if (isFALSE(x = internal$mu_fixed) && isFALSE(x = internal$nu_fixed)) {
      stop(
        "`setpoint` and `obs_intercept` cannot be estimated ",
        "at the same time at the moment."
      )
    }
  } else {
    if (isFALSE(x = internal$alpha_fixed) && isFALSE(x = internal$nu_fixed)) {
      stop(
        "`intercept` and `obs_intercept` cannot be estimated ",
        "at the same time at the moment."
      )
    }
  }
  args <- c(
    list(
      data = data,
      observed = observed,
      id = id,
      time = time,
      ct = ct,
      center = center
    ),
    internal,
    list(
      robust = FALSE,
      method = method,
      start = start,
      seed = control$seed,
      tries_explore = control$tries_explore,
      tries_local = control$tries_local,
      max_attempts = control$max_attempts,
      rescue = control$rescue,
      stable = stable,
      silent = control$silent,
      ncores = control$ncores,
      scale = scale
    )
  )
  list(
    args = args[names(x = formals(fun = .FitVARMxID))],
    se = se,
    bias_correct = bias_correct
  )
}
