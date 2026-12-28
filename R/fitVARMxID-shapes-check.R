#' Check the Shapes of `free`, `lbound`, `ubound`, and `equal`
#'
#' Runs once per call. The names of the blocks are checked before
#' (`.CheckFitVARMxIDBlocks()`), the shapes of `values` after
#' (`.CheckFitVARMxIDPerID()`).
#'
#' @param k Positive integer. Number of observed variables.
#' @param free,lbound,ubound,equal Lists by block. See [FitVARMxID()].
#'
#' @return `TRUE`, invisibly; an error that names the argument otherwise.
#'
#' @family VAR Functions
#' @keywords fitVARMxID internal
#' @noRd
.CheckFitVARMxIDShapes <- function(k,
                                   free,
                                   lbound,
                                   ubound,
                                   equal) {
  cov_blocks <- c("noise", "error", "init_cov")
  Stop <- function(which,
                   block,
                   what) {
    stop(
      "`",
      which,
      "$",
      block,
      "` must be ",
      what,
      ".",
      call. = FALSE
    )
  }
  square <- paste0("a ", k, " by ", k, " matrix")
  Shape <- function(x,
                    block) {
    # one value, or one for each element
    if (length(x = x) == 1) {
      TRUE
    } else if (block %in% c("effects", cov_blocks) && is.matrix(x = x)) {
      all(dim(x = x) == k)
    } else if (block == "effects") {
      length(x = x) == k * k
    } else {
      length(x = x) == k
    }
  }
  for (block in names(x = free)) {
    x <- free[[block]]
    ok <- is.null(x = x) || (
      is.logical(x = x) && !anyNA(x = x) &&
        Shape(x = x, block = block) &&
        (!(block %in% cov_blocks) || length(x = x) == 1 || is.matrix(x = x))
    )
    if (!ok) {
      Stop(
        which = "free",
        block = block,
        what = paste0(
          "`TRUE`, `FALSE`, or ",
          if (block %in% cov_blocks) {
            paste0("a ", k, " by ", k, " symmetric logical matrix")
          } else if (block == "effects") {
            paste0("a ", k, " by ", k, " logical matrix")
          } else {
            paste0(k, " logical values")
          },
          ", without `NA`"
        )
      )
    }
  }
  bounds <- list(lbound = lbound, ubound = ubound)
  for (which in names(x = bounds)) {
    for (block in names(x = bounds[[which]])) {
      x <- bounds[[which]][[block]]
      ok <- is.null(x = x) || (
        (is.numeric(x = x) || all(is.na(x = x))) &&
          Shape(x = x, block = block)
      )
      if (!ok) {
        Stop(
          which = which,
          block = block,
          what = paste0(
            "one number or ",
            if (block == "effects") {
              square
            } else {
              paste0(k, " numbers")
            },
            " (`NA` for no bound)"
          )
        )
      }
    }
  }
  for (block in names(x = equal)) {
    x <- equal[[block]]
    ok <- is.null(x = x) ||
      (is.logical(x = x) && length(x = x) == 1 && !is.na(x = x))
    if (!ok) {
      Stop(
        which = "equal",
        block = block,
        what = "`TRUE` or `FALSE`"
      )
    }
  }
  invisible(x = TRUE)
}
