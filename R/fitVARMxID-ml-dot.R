.FitVARMxIDML <- function(model,
                          seed,
                          robust,
                          start,
                          tries_explore,
                          tries_local,
                          max_attempts,
                          rescue,
                          silent,
                          ncores,
                          user_bounds = NULL) {
  # maximum likelihood fit of the models of every id (method = "ml"),
  # with the same output as .FitVARMxIDOLSAll()
  # Softplus diagonal parameters underlying directly
  # estimated covariance matrices.
  #
  # Their lower bounds are admissible boundary solutions
  # corresponding to effectively zero variance components.
  free_parameters <- OpenMx::omxGetParameters(
    model = model[[1L]]
  )

  covariance_d_labels <- grep(
    pattern = "^(psi_d|theta_d|sigma0_d)(_|$)",
    x = names(x = free_parameters),
    value = TRUE
  )

  allowed_bounds <- list(
    lower = covariance_d_labels,
    upper = character(length = 0)
  )

  if (isFALSE(x = silent) && interactive()) {
    # nocov start
    cat("\nModel fitting...\n")
    # nocov end
  }

  # the rescue passes do not move the bounds the user gave
  control <- .FitVARMxIDControl()
  control$relax_exclude <- user_bounds
  # each id's whole pipeline in one worker;
  # an error in one worker marks that id only
  passes <- .FitVARMxIDApply(
    x = model,
    fun = function(model,
                   ...) {
      tryCatch(
        expr = .FitVARMxIDFitPasses(
          model = model,
          ...
        ),
        error = function(e) {
          list(
            error = conditionMessage(c = e)
          )
        }
      )
    },
    ncores = ncores,
    seed = seed,
    robust = robust,
    start = start,
    tries_explore = tries_explore,
    tries_local = tries_local,
    max_attempts = max_attempts,
    silent = silent,
    allowed_bounds = allowed_bounds,
    control = control
  )
  if (isTRUE(x = rescue)) {
    passes <- .FitVARMxIDRescue(
      passes = passes,
      seed = seed,
      tries = tries_local,
      silent = silent,
      allowed_bounds = allowed_bounds,
      control = control,
      ncores = ncores
    )
  }

  # a worker that failed outside the passes keeps the id's model
  fit <- mapply(
    FUN = function(x, m) {
      if (is.list(x = x) && inherits(x = x$fit, what = "MxModel")) {
        x$fit
      } else {
        m
      }
    },
    x = passes,
    m = model,
    SIMPLIFY = FALSE
  )
  converged <- vapply(
    X = passes,
    FUN = function(x) {
      is.list(x = x) && isTRUE(x = x$converged)
    },
    FUN.VALUE = logical(length = 1)
  )
  # the pass that ended each id's fit, the test that accepted it,
  # whether it ended at a boundary solution, and its time in seconds
  fitting <- data.frame(
    id = names(x = model),
    step = vapply(
      X = passes,
      FUN = function(x) {
        if (is.list(x = x) && is.character(x = x$step)) {
          x$step
        } else {
          NA_character_
        }
      },
      FUN.VALUE = character(length = 1)
    ),
    criterion = vapply(
      X = passes,
      FUN = function(x) {
        if (is.list(x = x) && is.character(x = x$criterion)) {
          x$criterion
        } else {
          NA_character_
        }
      },
      FUN.VALUE = character(length = 1)
    ),
    boundary = vapply(
      X = passes,
      FUN = function(x) {
        is.list(x = x) && isTRUE(x = x$boundary)
      },
      FUN.VALUE = logical(length = 1)
    ),
    seconds = vapply(
      X = passes,
      FUN = function(x) {
        if (is.list(x = x) && is.numeric(x = x$seconds)) {
          x$seconds
        } else {
          NA_real_
        }
      },
      FUN.VALUE = numeric(length = 1)
    ),
    stringsAsFactors = FALSE
  )
  rownames(x = fitting) <- NULL
  if (robust) {
    sandwich <- lapply(
      X = passes,
      FUN = function(x) {
        if (is.list(x = x)) {
          x$sandwich
        } else {
          NULL
        }
      }
    )
  } else {
    sandwich <- NULL
  }

  errors <- vapply(
    X = passes,
    FUN = function(x) {
      if (is.list(x = x) && is.character(x = x$error)) {
        x$error
      } else if (inherits(x = x, what = "try-error")) {
        as.character(x = x)
      } else {
        NA_character_
      }
    },
    FUN.VALUE = character(length = 1)
  )
  model_names <- names(x = model)
  names(x = errors) <- model_names
  names(x = fit) <- model_names
  names(x = converged) <- model_names
  if (!is.null(x = sandwich)) {
    names(x = sandwich) <- model_names
  }

  list(
    model = model,
    fit = fit,
    converged = converged,
    robust = sandwich,
    fitting = fitting,
    errors = errors
  )
}
