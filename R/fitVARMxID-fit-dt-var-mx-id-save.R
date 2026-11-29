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
#' @inheritParams FitVARMxID
#' @param path Character string.
#'   Path to the directory where the individual fitted model objects are saved.
#'   The directory must already exist.
#' @param prefix Character string.
#'   Prefix used for the saved file names.
#'   Files are saved as `prefix_id.Rds`.
#' @param overwrite Logical.
#'   If `TRUE`, existing saved fitted model objects from a previous run are
#'   overwritten. If `FALSE`, existing files are left unchanged and are read
#'   from disk instead.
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
#'     \item{output}{A list of fitted OpenMx models.}
#'     \item{converged}{A named logical vector indicating converged cases.}
#'     \item{robust}{A list of output from [OpenMx::imxRobustSE()]
#'       with argument `details = TRUE` for each `id` if `robust = TRUE`;
#'       otherwise `NULL`.}
#'     \item{fitting}{A data frame with one row per `id`:
#'       the fitting pass that ended the fit (`step`),
#'       the test that accepted it (`criterion`),
#'       whether it ended at a boundary solution (`boundary`),
#'       and the time in seconds (`seconds`); see [FitVARMxID()].}
#'   }
#'   In addition, each individual fit is saved to disk as an \file{.Rds} file.
#'   If a model fails for a given ID, an error object is saved as
#'   `prefix_id_error.Rds`, and that ID is omitted from the returned collated
#'   `varmxid` object.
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
#' # Fit the model with person-mean centering ---------------------------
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
#' Hunter, M. D. (2017).
#' State space modeling in an open source, modular,
#' structural equation modeling environment.
#' *Structural Equation Modeling: A Multidisciplinary Journal*,
#' *25*(2), 307--324.
#' \doi{10.1080/10705511.2017.1369354}
#'
#' Neale, M. C., Hunter, M. D., Pritikin, S. M.,
#' Zahery, M., Brick, T. R., Kirkpatrick, R. M., Estabrook, R.,
#' Bates, T. C., Maes, H. H., & Boker, S. M. (2015).
#' OpenMx 2.0: Extended structural equation and statistical modeling.
#' *Psychometrika*,
#' *81*(2), 535--549.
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
                           mu_fixed = FALSE,
                           mu_free = NULL,
                           mu_values = NULL,
                           mu_lbound = NULL,
                           mu_ubound = NULL,
                           alpha_fixed = FALSE,
                           alpha_free = NULL,
                           alpha_values = NULL,
                           alpha_lbound = NULL,
                           alpha_ubound = NULL,
                           beta_fixed = FALSE,
                           beta_free = NULL,
                           beta_values = NULL,
                           beta_lbound = NULL,
                           beta_ubound = NULL,
                           psi_diag = FALSE,
                           psi_fixed = FALSE,
                           psi_d_free = NULL,
                           psi_d_values = NULL,
                           psi_d_lbound = NULL,
                           psi_d_ubound = NULL,
                           psi_d_equal = FALSE,
                           psi_l_free = NULL,
                           psi_l_values = NULL,
                           psi_l_lbound = NULL,
                           psi_l_ubound = NULL,
                           nu_fixed = TRUE,
                           nu_free = NULL,
                           nu_values = NULL,
                           nu_lbound = NULL,
                           nu_ubound = NULL,
                           theta_diag = TRUE,
                           theta_fixed = TRUE,
                           theta_d_free = NULL,
                           theta_d_values = NULL,
                           theta_d_lbound = NULL,
                           theta_d_ubound = NULL,
                           theta_d_equal = FALSE,
                           theta_l_free = NULL,
                           theta_l_values = NULL,
                           theta_l_lbound = NULL,
                           theta_l_ubound = NULL,
                           mu0_fixed = TRUE,
                           mu0_func = TRUE,
                           mu0_free = NULL,
                           mu0_values = NULL,
                           mu0_lbound = NULL,
                           mu0_ubound = NULL,
                           sigma0_fixed = TRUE,
                           sigma0_func = TRUE,
                           sigma0_diag = FALSE,
                           sigma0_d_free = NULL,
                           sigma0_d_values = NULL,
                           sigma0_d_lbound = NULL,
                           sigma0_d_ubound = NULL,
                           sigma0_d_equal = FALSE,
                           sigma0_l_free = NULL,
                           sigma0_l_values = NULL,
                           sigma0_l_lbound = NULL,
                           sigma0_l_ubound = NULL,
                           robust = FALSE,
                           method = c("ml", "ols"),
                           start = c("data", "default"),
                           seed = NULL,
                           tries_explore = 100,
                           tries_local = 100,
                           max_attempts = 10,
                           silent = FALSE,
                           ncores = NULL) {
  .CheckOpenMx()
  if (isTRUE(center)) {
    if (isFALSE(mu_fixed) && isFALSE(nu_fixed)) {
      stop(
        "`mu` and `nu` cannot be modeled at the same time at the moment."
      )
    }
  } else {
    if (isFALSE(alpha_fixed) && isFALSE(nu_fixed)) {
      stop(
        "`alpha` and `nu` cannot be modeled at the same time at the moment."
      )
    }
  }
  if (isTRUE(ct) && is.null(time)) {
    stop(
      "Argument `time` cannot be `NULL` if `ct = TRUE`."
    )
  }
  if (!is.character(path) || length(path) != 1L) {
    stop(
      "Argument `path` must be a character string."
    )
  }
  if (!dir.exists(path)) {
    stop(
      "Directory specified in `path` does not exist."
    )
  }
  if (!is.character(prefix) || length(prefix) != 1L) {
    stop(
      "Argument `prefix` must be a character string."
    )
  }
  if (!is.logical(overwrite) || length(overwrite) != 1L) {
    stop(
      "Argument `overwrite` must be a logical value."
    )
  }
  method <- match.arg(method)
  start <- match.arg(start)
  ids <- sort(
    unique(data[[id]])
  )
  if (length(ids) == 0L) {
    stop(
      "No IDs found in `data`."
    )
  }
  ncores <- .FitVARMxIDNCores(
    ncores = ncores,
    n = length(ids)
  )
  args <- mget(
    x = names(formals())
  )
  # the arguments of .FitVARMxID for one id (serial within the id)
  args_id <- args[
    names(formals(.FitVARMxID))
  ]
  args_id["ncores"] <- list(NULL)
  foo <- function(i) {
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
      path,
      paste0(
        prefix,
        "_",
        i,
        "_error.Rds"
      )
    )
    tryCatch(
      expr = {
        if (overwrite || !file.exists(outfile)) {
          args_id$data <- data[
            which(data[[id]] == i), ,
            drop = FALSE
          ]
          out <- do.call(
            what = .FitVARMxID,
            args = args_id
          )
          saveRDS(
            object = out,
            file = outfile
          )
        } else if (!silent) {
          message(
            "Skipping ID ",
            i,
            " because ",
            outfile,
            " already exists."
          )
        }
        readRDS(
          file = outfile
        )
      },
      error = function(e) {
        saveRDS(
          object = list(
            id = i,
            error = conditionMessage(e),
            call = conditionCall(e)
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
        NULL
      }
    )
  }
  fit <- .FitVARMxIDApply(
    x = ids,
    fun = foo,
    ncores = ncores
  )
  fit <- fit[
    !sapply(
      X = fit,
      FUN = is.null
    )
  ]
  if (length(fit) == 0L) {
    stop(
      "No individual fits completed successfully. ",
      "See error files in `path`."
    )
  }
  get_model <- function(x) {
    x$model
  }
  get_output <- function(x) {
    if (!is.null(x$fit)) {
      x$fit
    } else {
      x$output
    }
  }
  get_converged <- function(x) {
    x$converged
  }
  get_robust <- function(x) {
    x$robust
  }
  model <- unlist(
    lapply(
      X = fit,
      FUN = get_model
    ),
    recursive = FALSE,
    use.names = TRUE
  )
  output <- unlist(
    lapply(
      X = fit,
      FUN = get_output
    ),
    recursive = FALSE,
    use.names = TRUE
  )
  converged <- unlist(
    lapply(
      X = fit,
      FUN = get_converged
    ),
    use.names = TRUE
  )
  if (isTRUE(robust)) {
    robust_out <- unlist(
      lapply(
        X = fit,
        FUN = get_robust
      ),
      recursive = FALSE,
      use.names = TRUE
    )
    if (length(robust_out) == 0L) {
      robust_out <- NULL
    }
  } else {
    robust_out <- NULL
  }
  fitting <- do.call(
    what = "rbind",
    args = lapply(
      X = fit,
      FUN = function(x) {
        x$fitting
      }
    )
  )
  id_names <- names(output)
  model <- model[id_names]
  converged <- converged[id_names]
  if (!is.null(robust_out)) {
    robust_out <- robust_out[id_names]
  }
  if (!is.null(fitting)) {
    fitting <- fitting[
      match(
        x = id_names,
        table = as.character(fitting$id)
      ), ,
      drop = FALSE
    ]
    rownames(fitting) <- NULL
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
    robust = robust_out,
    fitting = fitting
  )
  class(out) <- c(
    "varmxid",
    class(out)
  )
  out
}
