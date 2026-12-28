.FitVARMxIDJacobian <- function(model,
                                parnames,
                                labels) {
  # derivatives of the reported parameters `parnames` (`name[i,j]`)
  # with respect to the free parameters `labels` of a fitted model:
  # 1 for an element of a matrix (means, `effects`), and those of
  # sigma = l %*% diag(softplus(d)) %*% t(l) for a covariance block;
  # NULL when a parameter is neither (`stable = TRUE`)
  out <- matrix(
    data = 0,
    nrow = length(x = parnames),
    ncol = length(x = labels),
    dimnames = list(parnames, labels)
  )
  pattern <- "^([a-z0-9]+)\\[([0-9]+),([0-9]+)\\]$"
  ok <- all(grepl(pattern = pattern, x = parnames))
  block <- sub(pattern = pattern, replacement = "\\1", x = parnames)
  for (name in unique(x = block)[ok]) {
    rows <- which(x = block == name)
    pos <- cbind(
      as.integer(
        x = sub(pattern = pattern, replacement = "\\2", x = parnames[rows])
      ),
      as.integer(
        x = sub(pattern = pattern, replacement = "\\3", x = parnames[rows])
      )
    )
    mat <- model@matrices[[name]]
    column <- model@matrices[[paste0(name, "_d")]]
    if (!is.null(x = mat)) {
      cols <- match(x = mat@labels[pos], table = labels)
      ok <- ok && !anyNA(x = cols)
      out[cbind(rows, cols)] <- 1
    } else if (!is.null(x = column)) {
      d <- c(column@values)
      k <- length(x = d)
      l <- diag(x = k)
      sdiag <- model@matrices[[paste0(name, "_l")]]
      if (!is.null(x = sdiag)) {
        l <- l + sdiag@values
        scaled <- l %*% diag(
          x = .MxHelperSoftplus(x = d) + 1e-8,
          nrow = k
        )
        free <- which(x = sdiag@free, arr.ind = TRUE)
        for (m in seq_len(length.out = nrow(x = free))) {
          a <- free[m, 1]
          b <- free[m, 2]
          col <- match(x = sdiag@labels[a, b], table = labels)
          ok <- ok && !is.na(x = col)
          out[rows, col] <- out[rows, col] +
            (pos[, 1] == a) * scaled[pos[, 2], b] +
            (pos[, 2] == a) * scaled[pos[, 1], b]
        }
      }
      for (a in which(x = c(column@free))) {
        col <- match(x = column@labels[a, 1], table = labels)
        ok <- ok && !is.na(x = col)
        out[rows, col] <- out[rows, col] +
          stats::plogis(q = d[a]) * l[pos[, 1], a] * l[pos[, 2], a]
      }
    } else {
      ok <- FALSE
    }
  }
  if (ok) {
    out
  } else {
    NULL
  }
}
