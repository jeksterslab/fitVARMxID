#' Map the Deprecated Arguments of FitVARMxID
#'
#' The per-matrix arguments of fitVARMxID 1.0.7 and earlier
#' (`beta_free`, `psi_d_values`, ...), `robust`,
#' and the fitting options
#' (`seed`, `tries_explore`, `tries_local`, `max_attempts`, `silent`,
#' `ncores`) are caught in `...` of [FitVARMxID()].
#' The per-matrix arguments are the internal arguments,
#' so they replace the translated ones as given,
#' and the fit equals that of 1.0.7.
#' One warning per call names each old argument and its replacement.
#' An old argument and a new one for the same block is an error.
#' Deprecated in 1.1.0; removed in the release after.
#'
#' @param dots List. The arguments caught in `...`.
#' @param internal List. The internal arguments from `.FitVARMxIDBlocks()`.
#' @param used Character vector.
#'   The blocks and the structure arguments given with the new names.
#' @param se Character string. See [FitVARMxID()].
#' @param control List. See [FitVARMxIDControl()].
#'
#' @return A list with the elements `internal`, `se`, and `control`.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.FitVARMxIDDeprecated <- function(dots,
                                  internal,
                                  used,
                                  se,
                                  control) {
  if (length(x = dots) > 0) {
    if (is.null(x = names(x = dots)) || any(names(x = dots) == "")) {
      stop(
        "Unnamed arguments in `...`: every argument must be named."
      )
    }
    roles <- c(
      mu = "setpoint",
      alpha = "intercept",
      beta = "effects",
      psi = "noise",
      nu = "obs_intercept",
      theta = "error",
      mu0 = "init_mean",
      sigma0 = "init_cov"
    )
    tuning <- c(
      "seed",
      "tries_explore",
      "tries_local",
      "max_attempts",
      "silent",
      "ncores"
    )
    old <- names(x = dots)
    bad <- setdiff(x = old, y = c(names(x = internal), "robust", tuning))
    if (length(x = bad) > 0) {
      stop(
        paste0(
          "Unused arguments: ",
          paste0("`", bad, "`", collapse = ", "),
          "."
        )
      )
    }
    greek <- intersect(x = old, y = names(x = internal))
    prefix <- sub(
      pattern = "^(mu0|sigma0|mu|alpha|beta|psi|nu|theta)_.*$",
      replacement = "\\1",
      x = greek
    )
    role <- unname(obj = roles[prefix])
    structure <- c(
      psi_diag = "noise",
      theta_diag = "error",
      theta_fixed = "error",
      mu0_fixed = "initial",
      mu0_func = "initial",
      sigma0_fixed = "initial",
      sigma0_func = "initial"
    )
    target <- ifelse(
      test = greek %in% names(x = structure),
      yes = structure[greek],
      no = role
    )
    clash <- unique(
      x = c(
        greek[role %in% used],
        greek[target %in% used]
      )
    )
    if ("robust" %in% old && "se" %in% used) {
      clash <- c(clash, "robust")
    }
    if (any(tuning %in% old) && "control" %in% used) {
      clash <- c(clash, intersect(x = old, y = tuning))
    }
    if (length(x = clash) > 0) {
      stop(
        paste0(
          "Old and new arguments for the same block: ",
          paste0("`", clash, "`", collapse = ", "),
          ". Use the new arguments only."
        )
      )
    }
    suffix <- sub(
      pattern = "^(mu0|sigma0|mu|alpha|beta|psi|nu|theta)_",
      replacement = "",
      x = greek
    )
    list_name <- ifelse(
      test = grepl(pattern = "values$", x = suffix),
      yes = "values",
      no = ifelse(
        test = grepl(pattern = "lbound$", x = suffix),
        yes = "lbound",
        no = ifelse(
          test = grepl(pattern = "ubound$", x = suffix),
          yes = "ubound",
          no = ifelse(
            test = grepl(pattern = "equal$", x = suffix),
            yes = "equal",
            no = "free"
          )
        )
      )
    )
    new <- ifelse(
      test = greek %in% names(x = structure),
      yes = paste0("`", structure[greek], "`"),
      no = paste0("`", list_name, "$", role, "`")
    )
    msg <- if (length(x = greek) > 0) {
      paste0("`", greek, "` -> ", new)
    } else {
      character(length = 0)
    }
    for (i in greek) {
      internal[i] <- list(dots[[i]])
    }
    if ("robust" %in% old) {
      # OpenMx robust SEs are too small for a single series
      # (spec 2026-11-29-release-1-1-0, part D): "model" is used
      se <- "model"
      msg <- c(msg, "`robust` -> `se` (robust SEs dropped; \"model\" used)")
    }
    for (i in intersect(x = old, y = tuning)) {
      control[i] <- list(dots[[i]])
      msg <- c(
        msg,
        paste0("`", i, "` -> `control = FitVARMxIDControl(", i, ")`")
      )
    }
    .CheckFitVARMxIDControl(
      control = control
    )
    warning(
      paste0(
        "Deprecated arguments (fitVARMxID 1.1.0; ",
        "removed in the next release):\n",
        paste0("  ", msg, collapse = "\n")
      ),
      call. = FALSE
    )
  }
  list(
    internal = internal,
    se = se,
    control = control
  )
}
