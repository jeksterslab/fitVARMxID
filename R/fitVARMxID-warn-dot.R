.FitVARMxIDWarn <- function(diagnostics) {
  # one warning for the ids that did not converge (by reason)
  # and one for the variances at their lower bound,
  # at the end of the call, not one per id
  failed <- !diagnostics$converged
  if (any(failed)) {
    counts <- table(diagnostics$reason[failed])
    warning(
      paste0(
        sum(failed),
        " of ",
        length(x = failed),
        " ids did not converge or were skipped (",
        paste0(names(x = counts), ": ", counts, collapse = ", "),
        "); see `converged(fit, details = TRUE)`."
      ),
      call. = FALSE
    )
  }
  bound <- diagnostics$converged & !is.na(x = diagnostics$var_at_bound)
  if (any(bound)) {
    warning(
      paste0(
        sum(bound),
        " converged ids have a variance at its lower bound ",
        "(its standard error is not usable); ",
        "see `converged(fit, details = TRUE)`."
      ),
      call. = FALSE
    )
  }
  # `var_near_zero`, by condition and block: a variance near zero
  # (not counted again for an id with a variance at its bound),
  # or a near singular matrix (an eigenvalue, not a variance)
  roles <- c(psi = "noise", theta = "error")
  flags <- strsplit(
    x = ifelse(
      test = diagnostics$converged & !is.na(x = diagnostics$var_near_zero),
      yes = diagnostics$var_near_zero,
      no = ""
    ),
    split = ", ",
    fixed = TRUE
  )
  Blocks <- function(pattern,
                     keep) {
    # the blocks of each id with a flag that matches `pattern`
    lapply(
      X = seq_along(along.with = flags),
      FUN = function(j) {
        x <- grep(pattern = pattern, x = flags[[j]], value = TRUE)
        if (keep[j]) {
          unique(x = sub(pattern = "[[ ].*$", replacement = "", x = x))
        } else {
          character(length = 0)
        }
      }
    )
  }
  Text <- function(blocks,
                   what) {
    # one part of the warning: the number of ids and the count by block
    hit <- lengths(x = blocks) > 0
    if (any(hit)) {
      counts <- table(unlist(x = blocks))
      paste0(
        sum(hit),
        " converged ids have ",
        what,
        " (",
        paste0(
          roles[names(x = counts)],
          ": ",
          counts,
          collapse = ", "
        ),
        ")"
      )
    }
  }
  near <- c(
    Text(
      blocks = Blocks(pattern = "\\[", keep = !bound),
      what = "a variance estimated near zero"
    ),
    Text(
      blocks = Blocks(
        pattern = "near singular",
        keep = rep(x = TRUE, times = length(x = flags))
      ),
      what = paste0(
        "a near singular covariance matrix ",
        "(an eigenvalue of its correlation matrix near zero)"
      )
    )
  )
  if (length(x = near) > 0) {
    warning(
      paste0(
        paste0(near, collapse = "; "),
        ": if it is zero, their standard errors are too small; ",
        "see `converged(fit, details = TRUE)$var_near_zero`."
      ),
      call. = FALSE
    )
  }
  invisible(x = NULL)
}
