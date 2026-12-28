#' Refit Some IDs of a Fitted Model
#'
#' Fits the given ids again with other fitting options
#' (starting values, tries, seed, rescue ladder)
#' and puts the new fits in place of the old ones.
#' The model of each `id` is the model of `object`:
#' only the fitting options can change.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param object Object of class `varmxid`
#'   from [FitVARMxID()] or [FitVARMxIDSave()] with `method = "ml"`.
#' @param id Vector of ids to refit.
#'   The default is every id that did not converge.
#' @param start Character string.
#'   Starting values, as in [FitVARMxID()].
#'   `NULL` (the default) keeps the choice of `object`.
#' @param control Fitting options from [FitVARMxIDControl()],
#'   for example more tries or another `seed`.
#'   Each `id` keeps the units it was fitted in:
#'   `scale` in `control` is not used.
#'
#' @return `object` with the new fits of `id`
#'   in `model`, `output`, `converged`, `fitting`, and `diagnostics`
#'   (and, for a fit with `se = "small"` or `bias_correct = TRUE`,
#'   in `small` and `bias`).
#'   A refit replaces the old fit whether or not it converges.
#'   The rescue from the estimates of other ids
#'   (`rescue` in [FitVARMxIDControl()]) uses the refitted ids only.
#'
#' @examples
#' \donttest{
#' set.seed(42)
#' k <- 2
#' sim <- simStateSpace::SimSSMVARFixed(
#'   n = 3,
#'   time = 50,
#'   mu0 = rep(x = 0, times = k),
#'   sigma0_l = diag(k),
#'   alpha = rep(x = 0, times = k),
#'   beta = 0.5 * diag(k),
#'   psi_l = 0.3 * diag(k)
#' )
#' data <- as.data.frame(sim)
#' fit <- FitVARMxID(
#'   data = data,
#'   observed = c("y1", "y2"),
#'   id = "id",
#'   control = FitVARMxIDControl(seed = 42, ncores = 1)
#' )
#' fit <- Refit(
#'   object = fit,
#'   id = 1,
#'   control = FitVARMxIDControl(seed = 1, tries_local = 50, ncores = 1)
#' )
#' converged(fit)
#' }
#'
#' @family VAR Functions
#' @keywords fitVARMxID fit
#' @export
Refit <- function(object,
                  id = NULL,
                  start = NULL,
                  control = FitVARMxIDControl()) {
  .CheckOpenMx()
  if (!inherits(x = object, what = "varmxid")) {
    stop(
      "`object` must be a fit from `FitVARMxID()` or `FitVARMxIDSave()`."
    )
  }
  if (.FitVARMxIDIsOLS(object = object)) {
    stop(
      "`Refit()` needs a fit with `method = \"ml\"` ",
      "(`method = \"ols\"` has a closed form)."
    )
  }
  .CheckFitVARMxIDControl(
    control = control
  )
  ids_all <- names(x = object$converged)
  if (is.null(x = id)) {
    id <- ids_all[!object$converged]
  }
  id <- unique(x = as.character(x = id))
  bad <- setdiff(x = id, y = ids_all)
  if (length(x = bad) > 0) {
    stop(
      paste0(
        "Ids not in `object`: ",
        paste0(bad, collapse = ", "),
        "."
      )
    )
  }
  if (length(x = id) == 0) {
    message("Every id converged: nothing to refit.")
  } else {
    args <- object$args[names(x = formals(fun = .FitVARMxID))]
    # per-id lists of values follow the refitted ids: one element per id
    # of the data (sorted ids), selected by id, not by position
    # in `object` (which can lack ids)
    ids_data <- as.character(
      x = sort(
        x = unique(x = args$data[[args$id]])
      )
    )
    args <- .FitVARMxIDPerID(
      args = args,
      keep = ids_data %in% id,
      n = length(x = ids_data)
    )
    args$data <- args$data[
      as.character(x = args$data[[args$id]]) %in% id, ,
      drop = FALSE
    ]
    if (!is.null(x = start)) {
      args$start <- match.arg(
        arg = start,
        choices = c("data", "default")
      )
    }
    args["seed"] <- list(control$seed)
    args["tries_explore"] <- list(control$tries_explore)
    args["tries_local"] <- list(control$tries_local)
    args["max_attempts"] <- list(control$max_attempts)
    args["rescue"] <- list(control$rescue)
    args["silent"] <- list(control$silent)
    args["ncores"] <- list(control$ncores)
    res <- do.call(
      what = .FitVARMxID,
      args = args
    )
    new <- names(x = res$converged)
    # ids that failed keep their place (NULL model and fit)
    object$model[new] <- res$model[new]
    object$output[new] <- res$fit[new]
    object$converged[new] <- res$converged[new]
    if (!is.null(x = object$fitting)) {
      rows <- match(x = new, table = as.character(x = object$fitting$id))
      object$fitting[rows, names(x = res$fitting)] <- res$fitting
    }
    if (!is.null(x = object$diagnostics)) {
      rows <- match(x = new, table = as.character(x = object$diagnostics$id))
      object$diagnostics[rows, names(x = res$diagnostics)] <-
        res$diagnostics
    }
    object$refit <- c(
      object$refit,
      list(
        list(
          id = new,
          start = args$start,
          control = control
        )
      )
    )
    # the small-sample quantities and the warnings, for the new fits too
    object <- .FitVARMxIDFinish(
      object = object,
      bias_correct = object$bias_correct,
      ids = new
    )
  }
  object
}
