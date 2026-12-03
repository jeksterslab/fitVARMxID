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
                            dots,
                            call_names) {
  # the arguments of FitVARMxID() and FitVARMxIDSave() as the internal
  # Greek arguments of .FitVARMxID(), once per call (before the per-id
  # dispatch); `call_names`: the names of the caller's match.call()
  if (identical(x = se, y = "robust")) {
    warning(
      "`se = \"robust\"` is deprecated (fitVARMxID 1.1.0): ",
      "OpenMx robust SEs are too small for a single series; ",
      "`se = \"model\"` is used.",
      call. = FALSE
    )
    se <- "model"
  }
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
  if (isTRUE(x = ct) && is.null(x = time)) {
    stop(
      "Argument `time` cannot be `NULL` if `ct = TRUE`."
    )
  }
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
    equal = equal
  )
  used <- c(
    unlist(
      x = lapply(
        X = list(free, values, lbound, ubound, equal),
        FUN = names
      )
    ),
    intersect(
      x = call_names,
      y = c("noise", "error", "initial", "se", "control")
    )
  )
  deprecated <- .FitVARMxIDDeprecated(
    dots = dots,
    internal = internal,
    used = used,
    se = se,
    control = control
  )
  internal <- deprecated$internal
  se <- deprecated$se
  control <- deprecated$control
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
      ncores = control$ncores
    )
  )
  list(
    args = args[names(x = formals(fun = .FitVARMxID))],
    se = se,
    bias_correct = bias_correct
  )
}
