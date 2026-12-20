.FitVARMxIDBetaIsStable <- function(beta,
                                    ct) {
  # DT: every eigenvalue of modulus below 1;
  # CT: every eigenvalue with a negative real part
  eig <- eigen(
    x = beta,
    only.values = TRUE
  )$values
  if (isTRUE(x = ct)) {
    max(Re(z = eig)) < 0
  } else {
    max(Mod(z = eig)) < 1
  }
}
