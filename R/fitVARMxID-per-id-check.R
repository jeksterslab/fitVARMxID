#' Check the Per-ID Lists of Values
#'
#' @param internal List.
#'   Output of `.FitVARMxIDBlocks()`.
#' @param n Positive integer.
#'   Number of ids in the data.
#'
#' @return Returns `TRUE` invisibly.
#' @family Argument Checks
#' @keywords fitVARMxID check internal
#' @noRd
.CheckFitVARMxIDPerID <- function(internal,
                                  n) {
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
  invisible(x = TRUE)
}
