#' Fit First-Order Vector Autoregressive Models by ID and Save Results
#'
#' Fits a first-order vector autoregressive model separately for each unit ID
#' and saves each individual fitted model object to an \file{.Rds} file.
#' This function fits the same individual-level models as [FitVARMxID()], but
#' saves each individual fit to disk. For each unique value of `id`, the model
#' is fit using the corresponding subset of `data`. The fitted object for that
#' ID is saved to `path` with file name `prefix_id.Rds`, where `id` is replaced
#' by the unit ID value.
#' The value added by `FitVARMxIDSave()` is that the individual fits are
#' persisted to disk while the function still returns a collated object of
#' class `varmxid`, similar to the object returned by [FitVARMxID()].
#'
#' Each `id` is fitted alone, so the rescue from the estimates of the
#' other ids (`rescue` in [FitVARMxIDControl()]) is not available.
#'
#' @inheritParams FitVARMxID
#' @param path Character string.
#'   Path to the directory where the individual fitted model objects are saved.
#'   The directory must already exist.
#' @param prefix Character string.
#'   Prefix used for the saved file names.
#'   Files are saved as `prefix_id.Rds`,
#'   so an `id` cannot contain `/` or a backslash.
#' @param overwrite Logical.
#'   If `TRUE`, existing saved fitted model objects from a previous run are
#'   overwritten. If `FALSE`, existing files are left unchanged and are read
#'   from disk instead; the call stops when a file is from other data or
#'   arguments (other than `ncores` and `silent`), from another version of
#'   fitVARMxID or OpenMx, with another optimizer, or from an earlier version
#'   of the file. The standard errors (`se`) and the bias correction
#'   (`bias_correct`) are computed again from the saved fit.
#'
#' @return Returns an object of class `varmxid`, with the same general
#'   structure as [FitVARMxID()]. The object collates the individual saved
#'   fits and contains:
#'   \describe{
#'     \item{call}{Function call.}
#'     \item{args}{List of function arguments, including `path`, `prefix`,
#'       and `overwrite`.}
#'     \item{fun}{Function used (`"FitVARMxIDSave"`).}
#'     \item{model}{A list of generated OpenMx models.}
#'     \item{output}{A list of fitted OpenMx models
#'       (with `method = "ols"`, lists with the estimates).}
#'     \item{converged}{A named logical vector indicating converged cases.}
#'     \item{se}{The `se` of the fit, the default of the methods.}
#'     \item{bias_correct}{The `bias_correct` of the fit.}
#'     \item{small}{With `se = "small"`, the list of small-sample
#'       sampling covariance matrices of the converged ids.}
#'     \item{bias}{With `bias_correct = TRUE`, the list of bias matrices
#'       of `effects` of the converged ids.}
#'     \item{fitting}{A data frame with one row per `id`:
#'       the fitting pass that ended the fit (`step`),
#'       the test that accepted it (`criterion`),
#'       whether it ended at a boundary solution (`boundary`),
#'       and the time in seconds (`seconds`); see [FitVARMxID()].}
#'     \item{diagnostics}{A data frame with one row per `id`;
#'       see [FitVARMxID()] and [converged()].}
#'     \item{scale}{The units each `id` was fitted in;
#'       see the section Units of [FitVARMxID()].}
#'   }
#'   In addition, each individual fit is saved to disk as an \file{.Rds} file.
#'   If the fit of an ID stops with an error, the error is saved as
#'   `id.Rds` in the folder `prefix_error` of `path`,
#'   and that ID stays in the returned object as not converged
#'   (`reason` `"error"` in [converged()] with `details = TRUE`),
#'   as in [FitVARMxID()].
#'
#' @examples
#' \donttest{
#' # Generate data using the simStateSpace package ----------------------
#' set.seed(42)
#' n <- 5
#' time <- 100
#' p <- 2
#' alpha <- rep(x = 0, times = p)
#' beta <- 0.50 * diag(p)
#' psi <- 0.001 * diag(p)
#' psi_l <- t(chol(psi))
#' mu0 <- simStateSpace::SSMMeanEta(
#'   beta = beta,
#'   alpha = alpha
#' )
#' sigma0 <- simStateSpace::SSMCovEta(
#'   beta = beta,
#'   psi = psi
#' )
#' sigma0_l <- t(chol(sigma0))
#' sim <- simStateSpace::SimSSMVARFixed(
#'   n = n,
#'   time = time,
#'   mu0 = mu0,
#'   sigma0_l = sigma0_l,
#'   alpha = alpha,
#'   beta = beta,
#'   psi_l = psi_l
#' )
#' data <- as.data.frame(sim)
#'
#' # Save results to a temporary directory ------------------------------
#' path <- tempdir()
#'
#' # Fit the model with the set point of each person --------------------
#' fit <- FitVARMxIDSave(
#'   data = data,
#'   observed = paste0("y", seq_len(p)),
#'   id = "id",
#'   center = TRUE,
#'   path = path,
#'   prefix = "fitvarmx_centered"
#' )
#' print(fit)
#' summary(fit)
#' coef(fit)
#' vcov(fit)
#' converged(fit)
#' confint(fit)
#' plot(fit)
#' }
#'
#' @references
#' Hunter, M. D. (2018).
#' State space modeling in an open source, modular,
#' structural equation modeling environment.
#' *Structural Equation Modeling: A Multidisciplinary Journal*,
#' *25*(2), 307-324.
#' \doi{10.1080/10705511.2017.1369354}
#'
#' Neale, M. C., Hunter, M. D., Pritikin, J. N.,
#' Zahery, M., Brick, T. R., Kirkpatrick, R. M., Estabrook, R.,
#' Bates, T. C., Maes, H. H., & Boker, S. M. (2016).
#' OpenMx 2.0: Extended structural equation and statistical modeling.
#' *Psychometrika*,
#' *81*(2), 535-549.
#' \doi{10.1007/s11336-014-9435-8}
#'
#' @family VAR Functions
#' @keywords fitVARMxID fit
#' @export
FitVARMxIDSave <- function(data,
                           observed,
                           id,
                           time = NULL,
                           ct = FALSE,
                           center = TRUE,
                           path = getwd(),
                           prefix = "fitvarmx",
                           overwrite = TRUE,
                           noise = c("full", "diag"),
                           error = c("none", "diag", "full"),
                           initial = c(
                             "stationary", "diffuse", "values"
                           ),
                           free = list(),
                           values = list(),
                           lbound = list(),
                           ubound = list(),
                           equal = list(),
                           stable = FALSE,
                           method = c("ml", "ols"),
                           start = c("data", "default"),
                           se = c("model", "small"),
                           bias_correct = FALSE,
                           control = FitVARMxIDControl(),
                           ...) {
  .CheckOpenMx()
  if (!is.character(x = path) || length(x = path) != 1L) {
    stop(
      "Argument `path` must be a character string."
    )
  }
  if (!dir.exists(paths = path)) {
    stop(
      "Directory specified in `path` does not exist."
    )
  }
  if (!is.character(x = prefix) || length(x = prefix) != 1L) {
    stop(
      "Argument `prefix` must be a character string."
    )
  }
  if (!is.logical(x = overwrite) || length(x = overwrite) != 1L) {
    stop(
      "Argument `overwrite` must be a logical value."
    )
  }
  noise <- match.arg(arg = noise)
  error <- match.arg(arg = error)
  .CheckFitVARMxIDInitial(
    initial = initial
  )
  initial <- match.arg(arg = initial)
  method <- match.arg(arg = method)
  start <- match.arg(arg = start)
  prepared <- .FitVARMxIDArgs(
    data = data,
    observed = observed,
    id = id,
    time = time,
    ct = ct,
    center = center,
    noise = noise,
    error = error,
    initial = initial,
    free = free,
    values = values,
    lbound = lbound,
    ubound = ubound,
    equal = equal,
    stable = stable,
    method = method,
    start = start,
    se = se,
    bias_correct = bias_correct,
    control = control,
    dots = list(...)
  )
  se <- prepared$se
  silent <- prepared$args$silent
  data <- prepared$args$data
  ids <- sort(
    x = unique(x = data[[id]])
  )
  if (any(grepl(pattern = "[/\\\\]", x = ids))) {
    stop(
      "The ids are part of the file names: they cannot contain ",
      "`/` or a backslash."
    )
  }
  ncores <- .FitVARMxIDNCores(
    ncores = prepared$args$ncores,
    n = length(x = ids)
  )
  args <- c(
    prepared$args,
    list(
      path = path,
      prefix = prefix,
      overwrite = overwrite
    )
  )
  # the arguments of .FitVARMxID for one id (serial within the id);
  # the data of one id are set per id, not copied whole to each worker
  args_id <- prepared$args
  args_id["data"] <- list(NULL)
  args_id["ncores"] <- list(NULL)
  # the errors in a folder of their own: no error file of one id
  # is the fit of another
  errordir <- file.path(
    path,
    paste0(
      prefix,
      "_error"
    )
  )
  # the versions and the optimizer the saved fits depend on
  signature <- list(
    fitVARMxID = as.character(x = utils::packageVersion(pkg = "fitVARMxID")),
    OpenMx = as.character(x = utils::packageVersion(pkg = "OpenMx")),
    optimizer = OpenMx::mxOption(key = "Default optimizer")
  )
  foo <- function(pos) {
    i <- ids[pos]
    outfile <- file.path(
      path,
      paste0(
        prefix,
        "_",
        i,
        ".Rds"
      )
    )
    errorfile <- file.path(
      errordir,
      paste0(
        i,
        ".Rds"
      )
    )
    tryCatch(
      expr = {
        args_id <- .FitVARMxIDPerID(
          args = args_id,
          keep = pos,
          n = length(x = ids)
        )
        args_id$data <- data[
          which(x = data[[id]] == i), ,
          drop = FALSE
        ]
        # what the saved fit depends on, to check a fit read from disk
        settings <- args_id[
          setdiff(x = names(x = args_id), y = c("silent", "ncores", "data"))
        ]
        settings$data <- as.list(
          x = args_id$data[, c(id, time, observed), drop = FALSE]
        )
        settings$signature <- signature
        if (overwrite || !file.exists(outfile)) {
          out <- do.call(
            what = .FitVARMxID,
            args = args_id
          )
          saveRDS(
            object = c(out, list(settings = settings)),
            file = outfile
          )
          # the error of an earlier run
          unlink(x = errorfile, expand = FALSE)
        } else {
          out <- readRDS(
            file = outfile
          )
          if (!identical(x = out$settings, y = settings)) {
            out <- list(differs = TRUE)
          } else if (!silent) {
            message(
              "Skipping ID ",
              i,
              " because ",
              outfile,
              " already exists."
            )
          }
          out$settings <- NULL
        }
        out
      },
      error = function(e) {
        dir.create(path = errordir, showWarnings = FALSE)
        saveRDS(
          object = list(
            id = i,
            error = conditionMessage(c = e),
            call = conditionCall(c = e)
          ),
          file = errorfile
        )
        if (!silent) {
          message(
            "Model fitting failed for ID ",
            i,
            ". See ",
            errorfile,
            "."
          )
        }
        # the id stays, not converged, with the error (as FitVARMxID())
        rows <- which(x = data[[id]] == i)
        checks <- .CheckFitVARMxIDData(
          data = data[rows, , drop = FALSE],
          observed = observed,
          id = id,
          time = time,
          ct = ct
        )
        checks$message <- NA_character_
        .FitVARMxIDExpand(
          out = NULL,
          model = stats::setNames(
            object = list(e),
            nm = as.character(x = i)
          ),
          checks = checks,
          k = length(x = observed),
          ct = ct
        )
      }
    )
  }
  fit <- .FitVARMxIDApply(
    x = seq_along(along.with = ids),
    fun = foo,
    ncores = ncores
  )
  differs <- vapply(
    X = fit,
    FUN = function(x) {
      isTRUE(x = x$differs)
    },
    FUN.VALUE = logical(length = 1)
  )
  if (any(differs)) {
    stop(
      "With `overwrite = FALSE`, the saved fits of these ids ",
      "are from other data or arguments: ",
      paste0(ids[differs], collapse = ", "),
      ". Use `overwrite = TRUE`, or another `path` or `prefix`."
    )
  }
  get_model <- function(x) {
    x$model
  }
  get_output <- function(x) {
    if (!is.null(x = x$fit)) {
      x$fit
    } else {
      x$output
    }
  }
  get_converged <- function(x) {
    x$converged
  }
  # c() keeps the NULL model and fit of a skipped id
  model <- do.call(
    what = "c",
    args = lapply(
      X = fit,
      FUN = get_model
    )
  )
  output <- do.call(
    what = "c",
    args = lapply(
      X = fit,
      FUN = get_output
    )
  )
  converged <- unlist(
    x = lapply(
      X = fit,
      FUN = get_converged
    ),
    use.names = TRUE
  )
  fitting <- do.call(
    what = "rbind",
    args = lapply(
      X = fit,
      FUN = function(x) {
        x$fitting
      }
    )
  )
  diagnostics <- do.call(
    what = "rbind",
    args = lapply(
      X = fit,
      FUN = function(x) {
        x$diagnostics
      }
    )
  )
  id_names <- names(x = output)
  model <- model[id_names]
  converged <- converged[id_names]
  if (!is.null(x = fitting)) {
    rows <- match(
      x = id_names,
      table = as.character(x = fitting$id)
    )
    fitting <- fitting[rows, , drop = FALSE]
    rownames(x = fitting) <- NULL
  }
  if (!is.null(x = diagnostics)) {
    rows <- match(
      x = id_names,
      table = as.character(x = diagnostics$id)
    )
    diagnostics <- diagnostics[rows, , drop = FALSE]
    rownames(x = diagnostics) <- NULL
  }
  if (!silent) {
    cat(
      paste(
        "\nSee",
        path,
        "for the saved results.\n"
      )
    )
  }
  out <- list(
    call = match.call(),
    args = args,
    fun = "FitVARMxIDSave",
    model = model,
    output = output,
    converged = converged,
    se = se,
    fitting = fitting,
    diagnostics = diagnostics,
    scale = args$scale[c("observed", "time")]
  )
  class(x = out) <- c(
    "varmxid",
    class(x = out)
  )
  .FitVARMxIDFinish(
    object = out,
    bias_correct = prepared$bias_correct
  )
}
