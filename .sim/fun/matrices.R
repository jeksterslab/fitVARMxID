# the matrices from a named vector of coef()
Matrices <- function(x,
                     k,
                     ct) {
  Fill <- function(block, symmetric) {
    out <- matrix(data = 0, nrow = k, ncol = k)
    for (i in seq_len(length.out = k)) {
      for (j in seq_len(length.out = k)) {
        name <- paste0(block, "[", i, ",", j, "]")
        if (name %in% names(x = x)) {
          out[i, j] <- x[[name]]
          if (symmetric) {
            out[j, i] <- x[[name]]
          }
        }
      }
    }
    out
  }
  beta <- Fill(block = "beta", symmetric = FALSE)
  center <- "mu[1,1]" %in% names(x = x)
  first <- paste0(
    if (center) {
      "mu"
    } else {
      "alpha"
    },
    "[",
    seq_len(length.out = k),
    ",1]"
  )
  first <- unname(obj = x[first])
  list(
    mu = if (center) {
      first
    } else if (ct) {
      c(-solve(a = beta, b = first))
    } else {
      c(solve(a = diag(x = k) - beta, b = first))
    },
    beta = beta,
    psi = Fill(block = "psi", symmetric = TRUE),
    theta = Fill(block = "theta", symmetric = TRUE)
  )
}
