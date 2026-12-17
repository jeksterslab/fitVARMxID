.FitVARMxIDMethodArgs <- function(object,
                                  dots,
                                  blocks,
                                  se = NULL,
                                  sqrt = FALSE) {
  # the block switches of the methods (role names) as the Greek switches
  # of .FitVARMxIDParIdx(), and the SE choice (`NULL`: the fit's `se`);
  # the switches removed in 1.1.1 are an error that names the new ones
  .CheckFitVARMxIDDots(
    dots = dots,
    removed = c(
      mu = "`setpoint`",
      alpha = "`intercept`",
      beta = "`effects`",
      nu = "`obs_intercept`",
      psi = "`noise`",
      theta = "`error`",
      robust = "`se`"
    )
  )
  if (is.logical(x = se)) {
    stop(
      "A logical `se` was removed in fitVARMxID 1.1.1: use `sqrt`.",
      call. = FALSE
    )
  }
  .CheckFitVARMxIDRobust(
    se = se
  )
  if (is.null(x = se)) {
    se <- if (is.null(x = object$se)) {
      "model"
    } else {
      object$se
    }
  }
  se <- match.arg(
    arg = se,
    choices = c("model", "small")
  )
  list(
    mu = blocks$setpoint,
    alpha = blocks$intercept,
    beta = blocks$effects,
    nu = blocks$obs_intercept,
    psi = blocks$noise,
    theta = blocks$error,
    se = se,
    sqrt = isTRUE(x = sqrt)
  )
}
