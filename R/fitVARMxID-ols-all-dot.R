.FitVARMxIDOLSAll <- function(model,
                              observed,
                              center,
                              psi_diag,
                              robust,
                              ncores) {
  # method = "ols" for every id;
  # the same structure as .FitVARMxID() returns for method = "ml",
  # with one list per id in `fit` (see .FitVARMxIDOLS)
  parnames <- rownames(
    x = OpenMx::mxEvalByName(
      name = "parameter_vec",
      model = model[[1L]],
      compute = TRUE
    )
  )
  fit <- .FitVARMxIDApply(
    x = model,
    fun = function(x) {
      time0 <- proc.time()[["elapsed"]]
      # an error marks this id only
      out <- tryCatch(
        expr = .FitVARMxIDOLS(
          model = x,
          observed = observed,
          center = center,
          psi_diag = psi_diag,
          parnames = parnames
        ),
        error = function(e) {
          list(
            coef = stats::setNames(
              object = rep(x = NA_real_, times = length(x = parnames)),
              nm = parnames
            ),
            stable = NA,
            converged = FALSE,
            error = conditionMessage(c = e)
          )
        }
      )
      out$seconds <- proc.time()[["elapsed"]] - time0
      out
    },
    ncores = ncores
  )
  model_names <- names(x = model)
  names(x = fit) <- model_names
  converged <- vapply(
    X = fit,
    FUN = function(x) {
      isTRUE(x = x$converged)
    },
    FUN.VALUE = logical(length = 1)
  )
  unstable <- vapply(
    X = fit,
    FUN = function(x) {
      isFALSE(x = x$stable)
    },
    FUN.VALUE = logical(length = 1)
  )
  if (any(unstable)) {
    warning(
      "The `method = \"ols\"` estimate of `beta` is not stable ",
      "(an eigenvalue of modulus 1 or more) for the following ids: ",
      paste(
        model_names[unstable],
        collapse = ", "
      ),
      "."
    )
  }
  fitting <- data.frame(
    id = model_names,
    step = ifelse(
      test = converged,
      yes = "ols",
      no = NA_character_
    ),
    criterion = rep(
      x = NA_character_,
      times = length(x = model_names)
    ),
    boundary = rep(
      x = FALSE,
      times = length(x = model_names)
    ),
    seconds = vapply(
      X = fit,
      FUN = function(x) {
        x$seconds
      },
      FUN.VALUE = numeric(length = 1)
    ),
    stringsAsFactors = FALSE
  )
  rownames(x = fitting) <- NULL
  if (isTRUE(x = robust)) {
    sandwich <- lapply(
      X = fit,
      FUN = function(x) {
        list(
          cov = x$vcov_robust,
          SE = if (is.null(x = x$vcov_robust)) {
            NULL
          } else {
            sqrt(x = diag(x = x$vcov_robust))
          }
        )
      }
    )
  } else {
    sandwich <- NULL
  }
  list(
    model = model,
    fit = fit,
    converged = converged,
    robust = sandwich,
    fitting = fitting,
    errors = stats::setNames(
      object = vapply(
        X = fit,
        FUN = function(x) {
          if (is.null(x = x$error)) {
            NA_character_
          } else {
            x$error
          }
        },
        FUN.VALUE = character(length = 1)
      ),
      nm = model_names
    )
  )
}
