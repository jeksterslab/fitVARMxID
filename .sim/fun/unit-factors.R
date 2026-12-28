# the factors that take estimates (and standard errors) in the units `unit`
# (a row of Units()) to the original units; names: those of coef()
UnitFactors <- function(names,
                        unit,
                        ct) {
  s <- c(unit$y1, unit$y2)
  u <- if (ct) {
    unit$time
  } else {
    1
  }
  vapply(
    X = names,
    FUN = function(name) {
      block <- sub(pattern = "\\[.*$", replacement = "", x = name)
      at <- as.integer(
        x = strsplit(
          x = gsub(pattern = "^.*\\[|\\]$", replacement = "", x = name),
          split = ",",
          fixed = TRUE
        )[[1]]
      )
      switch(
        EXPR = block,
        mu = 1 / s[at[1]],
        beta = u * s[at[2]] / s[at[1]],
        psi = u / (s[at[1]] * s[at[2]]),
        theta = 1 / (s[at[1]] * s[at[2]]),
        stop("no factor for ", name)
      )
    },
    FUN.VALUE = numeric(length = 1)
  )
}
