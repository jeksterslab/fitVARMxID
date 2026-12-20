.FitVARMxIDParameters <- function(parnames,
                                  observed) {
  # parameter, block, to, from: string operations on the labels
  # (`name[i,j]`), shared by all ids
  roles <- c(
    mu = "setpoint",
    alpha = "intercept",
    beta = "effects",
    nu = "obs_intercept",
    psi = "noise",
    theta = "error"
  )
  pattern <- "^([A-Za-z0-9]+)\\[([0-9]+),([0-9]+)\\]$"
  greek <- sub(pattern = pattern, replacement = "\\1", x = parnames)
  i <- as.integer(x = sub(pattern = pattern, replacement = "\\2", x = parnames))
  j <- as.integer(x = sub(pattern = pattern, replacement = "\\3", x = parnames))
  matrix_block <- greek %in% c("beta", "psi", "theta")
  out <- data.frame(
    parameter = parnames,
    block = unname(obj = roles[greek]),
    to = observed[i],
    from = ifelse(
      test = matrix_block,
      yes = observed[j],
      no = NA_character_
    ),
    stringsAsFactors = FALSE
  )
  # the reported blocks, as coef(): not the initial condition
  out <- out[!is.na(x = out$block), , drop = FALSE]
  rownames(x = out) <- NULL
  out
}
