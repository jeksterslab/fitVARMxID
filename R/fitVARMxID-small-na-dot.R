.FitVARMxIDSmallNA <- function(vcov,
                               pattern = "^(mu|alpha|beta)\\[") {
  # se = "small" not available for an id: NA for the intercept
  # (or setpoint) and `effects` block that it replaces;
  # `pattern`: the rows and columns to set to NA
  hit <- grepl(
    pattern = pattern,
    x = rownames(x = vcov)
  )
  vcov[hit, ] <- NA_real_
  vcov[, hit] <- NA_real_
  vcov
}
