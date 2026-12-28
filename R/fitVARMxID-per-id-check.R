#' Check the Per-ID Lists of Values
#'
#' Checks the length of each per-id list,
#' and the shape of each value of `effects` and of the mean blocks
#' as given (before any reshaping), once per call.
#'
#' @param internal List.
#'   Output of `.FitVARMxIDBlocks()`.
#' @param n Positive integer.
#'   Number of ids in the data.
#' @param k Positive integer.
#'   Number of observed variables.
#'
#' @return Returns `TRUE` invisibly.
#' @family Argument Checks
#' @keywords fitVARMxID check internal
#' @noRd
.CheckFitVARMxIDPerID <- function(internal,
                                  n,
                                  k) {
  blocks <- c(
    mu_values = "setpoint",
    alpha_values = "intercept",
    beta_values = "effects",
    nu_values = "obs_intercept",
    psi_d_values = "noise",
    theta_d_values = "error",
    mu0_values = "init_mean",
    sigma0_d_values = "init_cov"
  )
  for (i in names(x = blocks)) {
    x <- internal[[i]]
    if (is.list(x = x) && !(length(x = x) %in% c(1L, n))) {
      stop(
        paste0(
          "`values$",
          blocks[[i]],
          "` is a list of ",
          length(x = x),
          "; give one element per `id` (",
          n,
          "), in the order of the sorted ids."
        )
      )
    }
  }
  # the shapes: `effects` k by k, a mean block k by 1;
  # a vector of all the elements, or one number for all of them
  shapes <- list(
    mu_values = c(k, 1L),
    alpha_values = c(k, 1L),
    beta_values = c(k, k),
    nu_values = c(k, 1L),
    mu0_values = c(k, 1L)
  )
  for (i in names(x = shapes)) {
    x <- internal[[i]]
    if (!is.list(x = x)) {
      x <- list(x)
    }
    shape <- shapes[[i]]
    ok <- vapply(
      X = x,
      FUN = function(x_i) {
        dims <- dim(x = x_i)
        if (is.null(x = x_i)) {
          TRUE
        } else if (is.null(x = dims)) {
          length(x = x_i) %in% c(1L, prod(shape))
        } else {
          identical(x = as.integer(x = dims), y = as.integer(x = shape))
        }
      },
      FUN.VALUE = logical(length = 1)
    )
    if (!all(ok)) {
      stop(
        paste0(
          "`values$",
          blocks[[i]],
          "` must be a ",
          shape[1],
          " by ",
          shape[2],
          " matrix, a vector of ",
          prod(shape),
          " numbers, or one number",
          if (length(x = x) > 1L) {
            paste0(
              " (element ",
              paste0(which(x = !ok), collapse = ", "),
              " of the list)"
            )
          },
          "."
        )
      )
    }
  }
  invisible(x = TRUE)
}
