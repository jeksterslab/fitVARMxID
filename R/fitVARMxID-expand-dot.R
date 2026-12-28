.FitVARMxIDExpand <- function(out,
                              model,
                              checks,
                              k,
                              ct,
                              scale = NULL) {
  # every id of the data, in the order of `checks` (sorted ids):
  # `out` holds the fitted ids (NULL when none was fitted),
  # `model` the built ids (an error condition for an id that failed
  # to build), and `checks` the data check of every id;
  # ids that were skipped or failed to build stay in the output
  # (NULL model and fit, not converged) and get a diagnostics row
  ids <- as.character(x = checks$id)
  n <- length(x = ids)
  Empty <- function() {
    stats::setNames(
      object = vector(mode = "list", length = n),
      nm = ids
    )
  }
  model_all <- Empty()
  fit_all <- Empty()
  converged <- stats::setNames(
    object = rep(x = FALSE, times = n),
    nm = ids
  )
  message <- stats::setNames(
    object = checks$message,
    nm = ids
  )
  reason <- stats::setNames(
    object = ifelse(
      test = is.na(x = checks$message),
      yes = NA_character_,
      no = "data"
    ),
    nm = ids
  )
  for (i in names(x = model)) {
    if (inherits(x = model[[i]], what = "error")) {
      reason[[i]] <- "error"
      message[[i]] <- conditionMessage(c = model[[i]])
    }
  }
  fitting <- data.frame(
    id = ids,
    step = ifelse(
      test = is.na(x = reason),
      yes = NA_character_,
      no = "skipped"
    ),
    criterion = NA_character_,
    boundary = FALSE,
    seconds = NA_real_,
    stringsAsFactors = FALSE
  )
  if (!is.null(x = out)) {
    fitted <- names(x = out$fit)
    model_all[fitted] <- out$model[fitted]
    fit_all[fitted] <- out$fit[fitted]
    converged[fitted] <- out$converged[fitted]
    rows <- match(x = fitted, table = ids)
    fitting[rows, c("step", "criterion", "boundary", "seconds")] <-
      out$fitting[, c("step", "criterion", "boundary", "seconds")]
    if (!is.null(x = out$errors)) {
      err <- out$errors[!is.na(x = out$errors)]
      reason[names(x = err)] <- "error"
      message[names(x = err)] <- err
    }
  }
  control <- .FitVARMxIDControl()
  rows <- lapply(
    X = seq_len(length.out = n),
    FUN = function(i) {
      fit <- if (is.na(x = reason[[i]])) {
        fit_all[[i]]
      } else {
        NULL
      }
      as.data.frame(
        x = .FitVARMxIDDiagnostics(
          fit = fit,
          ct = ct,
          control = control,
          scale = .FitVARMxIDScaleID(
            scale = scale,
            i = ids[[i]]
          )
        ),
        stringsAsFactors = FALSE
      )
    }
  )
  diagnostics <- do.call(
    what = "rbind",
    args = rows
  )
  # why an id that was fitted did not converge
  for (j in which(x = is.na(x = reason) & !converged)) {
    d <- diagnostics[j, ]
    f <- fit_all[[j]]
    reason[[j]] <- if (!inherits(x = f, what = "MxModel")) {
      # method = "ols": the iterations did not settle, or
      # too few pairs or a rank-deficient design
      if (length(x = f$coef) > 0 && all(is.finite(x = f$coef))) {
        "status"
      } else {
        "data"
      }
    } else if (!isTRUE(x = d$status_code %in% control$ok_codes)) {
      "status"
    } else if (isTRUE(x = fitting$boundary[j])) {
      "bounds"
    } else if (!isTRUE(x = d$hessian_pd)) {
      "hessian"
    } else if (
      .MxHelperIsGoodFit(
        x = f,
        grad_tol = control$grad_tol,
        ok_codes = control$ok_codes,
        require_finite_fit = control$require_finite_fit,
        nd_tol = control$nd_tol
      )
    ) {
      # every other test passed: an estimate is at a bound
      "bounds"
    } else {
      "gradient"
    }
  }
  diagnostics <- cbind(
    data.frame(
      id = ids,
      k = k,
      n_time = checks$n_time,
      n_complete = checks$n_complete,
      stringsAsFactors = FALSE
    ),
    diagnostics,
    fitting[, c("step", "criterion", "boundary", "seconds")],
    data.frame(
      reason = unname(obj = reason),
      message = unname(obj = message),
      converged = unname(obj = converged),
      stringsAsFactors = FALSE
    )
  )
  rownames(x = diagnostics) <- NULL
  list(
    model = model_all,
    fit = fit_all,
    converged = converged,
    robust = out$robust,
    fitting = fitting,
    diagnostics = diagnostics
  )
}
