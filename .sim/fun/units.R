# the units of one model: the data are multiplied by `y1` and `y2`, and time
# by `time`. No factor but 1 is a power of 2
Units <- function(ct) {
  if (ct) {
    out <- data.frame(
      unit = c(
        "time x 0.001", "time x 1/60", "x 1", "time x 24", "time x 60",
        "time x 1440", "time x 3600", "time x 60, data x 100"
      ),
      y1 = c(1, 1, 1, 1, 1, 1, 1, 100),
      time = c(0.001, 1 / 60, 1, 24, 60, 1440, 3600, 60)
    )
    out$y2 <- out$y1
  } else {
    out <- data.frame(
      unit = c(
        "data x 0.001", "data x 0.03", "x 1", "data x 30", "data x 100",
        "data x 1000", "y1 x 30", "y1 x 1000"
      ),
      y1 = c(0.001, 0.03, 1, 30, 100, 1000, 30, 1000),
      y2 = c(0.001, 0.03, 1, 30, 100, 1000, 1, 1),
      time = 1
    )
  }
  out[, c("unit", "y1", "y2", "time")]
}
