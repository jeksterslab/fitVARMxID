# the transition matrix (DT) or the drift matrix (CT); big: the vignettes
PopulationBeta <- function(big,
                           ct) {
  if (big && ct) {
    values <- c(
      -0.35667494, 0.77075340, -0.44994489,
      0, -0.51082562, 0.72928623,
      0, 0, -0.69314718
    )
  } else if (big) {
    values <- c(0.7, 0.5, -0.1, 0, 0.6, 0.4, 0, 0, 0.5)
  } else if (ct) {
    values <- c(-0.6, 0.2, -0.1, -0.5)
  } else {
    values <- c(0.6, 0.2, -0.1, 0.5)
  }
  matrix(data = values, nrow = sqrt(x = length(x = values)))
}
