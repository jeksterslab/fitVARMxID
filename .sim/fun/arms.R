# the arms of Layer 3: the value of `scale`, and the bounds of the arm
# `fixed` (the default of CRAN 1.0.6 and the public 1.1.0, 650)
Arms <- function(condition) {
  bound <- rep(x = 650, times = condition$k)
  list(
    scaled = list(scale = TRUE, ubound = list()),
    data = list(scale = FALSE, ubound = list()),
    fixed = list(
      scale = FALSE,
      ubound = c(
        list(noise = bound),
        if (condition$error != "none") {
          list(error = bound)
        }
      )
    )
  )
}
