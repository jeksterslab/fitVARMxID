.FitVARMxIDMethodArgs <- function(object,
                                  dots,
                                  blocks,
                                  se = NULL,
                                  sqrt = FALSE) {
  # the block switches of the methods (role names) as the Greek switches
  # of .FitVARMxIDParIdx(); the deprecated Greek switches, `robust`,
  # `se = "robust"`, and a logical `se` (now `sqrt`), with one warning
  # per call; the SE choice (`NULL`: the fit's `se`)
  roles <- c(
    mu = "setpoint",
    alpha = "intercept",
    beta = "effects",
    nu = "obs_intercept",
    psi = "noise",
    theta = "error"
  )
  old <- intersect(x = names(x = dots), y = c(names(x = roles), "robust"))
  msg <- character(length = 0)
  for (i in intersect(x = old, y = names(x = roles))) {
    blocks[[roles[[i]]]] <- dots[[i]]
    msg <- c(msg, paste0("`", i, "` -> `", roles[[i]], "`"))
  }
  if (is.logical(x = se)) {
    sqrt <- isTRUE(x = se)
    se <- NULL
    msg <- c(msg, "logical `se` -> `sqrt`")
  }
  if ("robust" %in% old) {
    msg <- c(msg, "`robust` -> `se` (robust SEs dropped; \"model\" used)")
    if (isTRUE(x = dots$robust)) {
      se <- "model"
    }
  }
  if (identical(x = se, y = "robust")) {
    se <- "model"
    msg <- c(msg, "`se = \"robust\"` -> `se = \"model\"` (robust SEs dropped)")
  }
  if (length(x = msg) > 0) {
    warning(
      paste0(
        "Deprecated arguments (fitVARMxID 1.1.0; ",
        "removed in the next release):\n",
        paste0("  ", msg, collapse = "\n")
      ),
      call. = FALSE
    )
  }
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
