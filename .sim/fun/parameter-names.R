# the names of coef() with center = TRUE
ParameterNames <- function(condition) {
  k <- condition$k
  at <- expand.grid(i = seq_len(length.out = k), j = seq_len(length.out = k))
  low <- at[at$i >= at$j, ]
  on <- at[at$i == at$j, ]
  Name <- function(block, x) {
    paste0(block, "[", x$i, ",", x$j, "]")
  }
  c(
    paste0("mu[", seq_len(length.out = k), ",1]"),
    Name(block = "beta", x = at),
    Name(block = "psi", x = low),
    switch(
      EXPR = condition$error,
      none = NULL,
      diag = Name(block = "theta", x = on),
      full = Name(block = "theta", x = low)
    )
  )
}
