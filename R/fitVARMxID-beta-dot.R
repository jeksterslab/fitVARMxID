.FitVARMxIDBeta <- function(k,
                            statenames,
                            beta_fixed,
                            beta_free,
                            beta_values,
                            beta_lbound,
                            beta_ubound,
                            ct,
                            stationary = FALSE) {
  # A
  # auto regression and cross regression coefficients
  if (isTRUE(x = beta_fixed)) {
    beta_free <- FALSE
  }
  m <- k
  n <- k
  values <- beta_values
  free_val <- beta_free
  lbound_val <- beta_lbound
  ubound_val <- beta_ubound
  vec <- TRUE
  row <- statenames
  col <- statenames
  name <- "beta"
  values <- .FitVARMxIDBetaValues(
    k = k,
    fixed = beta_fixed,
    free = beta_free,
    values = beta_values,
    ct = ct,
    stationary = stationary
  )
  if (is.null(x = lbound_val)) {
    if (isTRUE(x = ct)) {
      lbound_val <- matrix(
        data = NA,
        nrow = m,
        ncol = n
      )
    } else {
      lbound_val <- matrix(
        data = -2.5,
        nrow = m,
        ncol = n
      )
    }
  }
  if (is.null(x = ubound_val)) {
    if (isTRUE(x = ct)) {
      ubound_val <- matrix(
        data = NA,
        nrow = m,
        ncol = n
      )
      diag(x = ubound_val) <- -1e-10
    } else {
      ubound_val <- matrix(
        data = +2.5,
        nrow = m,
        ncol = n
      )
    }
  }
  if (isTRUE(x = beta_fixed)) {
    beta <- .MxHelperFullFixed(
      m = m,
      n = n,
      values = values,
      row = row,
      col = col,
      name = name
    )
  } else {
    beta <- .MxHelperFullMxMatrix(
      m = m,
      n = n,
      values = values,
      free_val = free_val,
      lbound_val = lbound_val,
      ubound_val = ubound_val,
      vec = vec,
      row = row,
      col = col,
      name = name
    )
  }
  a_mat <- list(
    a_mat = OpenMx::mxAlgebraFromString(
      algString = "beta",
      name = "A",
      dimnames = list(
        statenames,
        statenames
      )
    )
  )
  c(
    beta,
    a_mat
  )
}
