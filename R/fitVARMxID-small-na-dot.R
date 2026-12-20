.FitVARMxIDSmallNA <- function(vcov) {
  # se = "small" not available for an id: NA for the intercept
  # (or setpoint) and `effects` block that it replaces
  hit <- grepl(
    pattern = "^(mu|alpha|beta)\\[",
    x = rownames(x = vcov)
  )
  vcov[hit, ] <- NA_real_
  vcov[, hit] <- NA_real_
  vcov
}
