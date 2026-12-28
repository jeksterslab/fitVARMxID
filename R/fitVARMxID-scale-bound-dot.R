.FitVARMxIDScaleBound <- function(x,
                                  variances,
                                  block,
                                  which,
                                  free_val,
                                  id = NULL) {
  # the bounds `x` of the variances of `block` of one id (`id`, for the
  # message) in internal units;
  # `variances`: the variances that are 1 there, in the units of the data;
  # the limits of a bound (1e-8 and 700) are those of the internal units
  out <- x / variances
  used <- !is.na(x = x)
  if (!is.null(x = free_val)) {
    used <- used & free_val
  }
  if (which == "lbound") {
    # always holds: a free variance is above it in internal units
    out[used & x > 1e-8 & out <= 1e-8] <- NA_real_
  } else {
    Limit <- function(bad,
                      text,
                      limit) {
      if (any(bad)) {
        stop(
          "`ubound$",
          block,
          "` must be ",
          text,
          " ",
          paste0(
            signif(x = limit * variances[bad], digits = 3),
            " (element ",
            which(x = bad),
            ")",
            collapse = ", "
          ),
          if (!is.null(x = id)) {
            paste0(" for id ", id)
          },
          ", a limit that depends on the scale of the data.",
          call. = FALSE
        )
      }
    }
    Limit(
      bad = used & x > 1e-8 & out <= 1e-8,
      text = "greater than",
      limit = 1e-8
    )
    Limit(
      bad = used & out >= 700,
      text = "less than",
      limit = 700
    )
  }
  out
}
