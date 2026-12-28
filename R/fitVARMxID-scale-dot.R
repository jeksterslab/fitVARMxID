.FitVARMxIDScale <- function(data,
                             observed,
                             id,
                             time,
                             ct,
                             equal,
                             on,
                             bound = TRUE) {
  # the internal units of each id (spec 2026-12-21-scale, revision 2),
  # from grouped sums: no loop over the ids.
  # `unit`: `observed`, the standard deviation of each variable of an id
  # around the id's own mean, and `time`, the median time interval of
  # the id (1 in discrete time). Powers of 2, so that dividing the data
  # by them is exact. With `equal` for any block, one unit for all the
  # variables of an id, since the equality must hold in both units.
  # An id that fails the data check has the unit 1.
  # `observed` and `time`: the units the model is fitted in, that is,
  # `unit` when `on`, and 1 (the units of the data) otherwise.
  # `key`: the ids with the same `unit` have the same number.
  # `variance`: the variance of each variable of an id, in the units of
  # the data and not rounded (for `initial = "diffuse"`); 1 where there
  # is none.
  # `bound = FALSE`: no units at all (every unit is 1)
  Power <- function(x) {
    x[!is.finite(x = x) | x <= 0] <- NA_real_
    out <- 2^round(x = log2(x = x))
    out[!is.finite(x = out) | out <= 0] <- 1
    out
  }
  ids <- sort(
    x = unique(x = data[[id]])
  )
  n <- length(x = ids)
  k <- length(x = observed)
  units <- matrix(
    data = 1,
    nrow = n,
    ncol = k,
    dimnames = list(
      as.character(x = ids),
      observed
    )
  )
  unit_time <- stats::setNames(
    object = rep(x = 1, times = n),
    nm = as.character(x = ids)
  )
  variance <- units
  if (bound && n > 0) {
    checks <- .CheckFitVARMxIDData(
      data = data,
      observed = observed,
      id = id,
      time = time,
      ct = ct
    )
    group <- match(x = data[[id]], table = ids)
    rows <- which(x = is.na(x = checks$message)[group])
    group <- group[rows]
    Sums <- function(x,
                     g) {
      # the sum of `x` for each id (zero for an id without values)
      out <- numeric(length = n)
      if (length(x = x) > 0) {
        s <- rowsum(x = x, group = g)
        out[as.integer(x = rownames(x = s))] <- s[, 1]
      }
      out
    }
    if (length(x = rows) > 0) {
      for (j in seq_len(length.out = k)) {
        y <- as.numeric(x = data[[observed[j]]][rows])
        seen <- !is.na(x = y)
        y <- y[seen]
        g <- group[seen]
        m <- tabulate(bin = g, nbins = n)
        # centered first, so that large means do not cost digits
        y <- y - (Sums(x = y, g = g) / m)[g]
        units[, j] <- sqrt(x = Sums(x = y^2, g = g) / (m - 1))
      }
      variance[] <- units^2
      variance[!is.finite(x = variance) | variance <= 0] <- 1
      same <- is.list(x = equal) && any(
        vapply(
          X = equal,
          FUN = isTRUE,
          FUN.VALUE = logical(length = 1)
        )
      )
      if (same) {
        units[] <- exp(x = rowMeans(x = log(x = units)))
      }
      units[] <- Power(x = units)
      if (isTRUE(x = ct)) {
        # the median interval of each id: the middle of its sorted
        # intervals
        first <- order(group)
        gaps <- diff(x = as.numeric(x = data[[time]][rows[first]]))
        g <- group[first][-1]
        inside <- diff(x = group[first]) == 0 & !is.na(x = gaps)
        gaps <- gaps[inside]
        g <- g[inside]
        sorted <- order(g, gaps)
        gaps <- gaps[sorted]
        m <- tabulate(bin = g, nbins = n)
        before <- cumsum(x = c(0, m))[seq_len(length.out = n)]
        some <- m > 0
        middle <- rep(x = NA_real_, times = n)
        middle[some] <- 0.5 * (
          gaps[before[some] + (m[some] + 1) %/% 2] +
            gaps[before[some] + (m[some] + 2) %/% 2]
        )
        unit_time[] <- Power(x = middle)
      }
    }
  }
  unit <- list(
    observed = units,
    time = unit_time
  )
  signature <- do.call(
    what = paste,
    args = c(
      unname(
        obj = as.data.frame(
          x = cbind(units, unit_time)
        )
      ),
      list(sep = " ")
    )
  )
  out <- list(
    observed = units,
    time = unit_time,
    unit = unit,
    variance = variance,
    key = match(x = signature, table = unique(x = signature))
  )
  if (!on) {
    out$observed[] <- 1
    out$time[] <- 1
  }
  out
}
