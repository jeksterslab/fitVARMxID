.FitVARMxIDHessianRule <- function(model) {
  # the step size of the numerical Hessian for one id, from the current
  # values of its model, in the units it is fitted in
  # (spec 2026-12-26-hessian-step, revision 2).
  # OpenMx moves a parameter by up to 1000 times the step.
  # The offset is at most 0.01 (more is not local, less is lost in the
  # rounding of -2LL when there is measurement error), and smaller when
  # - `effects` is close to instability: the stationary initial
  #   condition does not exist beyond it (a fifth of the distance);
  # - an effect has a small standard error given the other parameters,
  #   as with a mean far from zero and `center = FALSE`
  #   (5 of these standard errors).
  # The step is not below 1e-7, the default of OpenMx.
  largest <- 1e-5
  smallest <- 1e-7
  Variances <- function(block) {
    # the diagonal of L D L'
    d <- model@matrices[[paste0(block, "_d")]]
    l <- model@matrices[[paste0(block, "_l")]]
    out <- .MxHelperSoftplus(x = d@values[, 1])
    if (!is.null(x = l)) {
      l <- l@values
      diag(x = l) <- 1
      out <- c(l^2 %*% out)
    }
    out
  }
  Rule <- function() {
    beta <- if (is.null(x = model@matrices$beta)) {
      # `stable = TRUE`: a function of other parameters
      OpenMx::mxEvalByName(
        name = "beta",
        model = model,
        compute = TRUE
      )
    } else {
      model@matrices$beta@values
    }
    data <- model@data@observed
    observed <- model@expectation@dims
    time <- setdiff(x = names(x = data), y = observed)
    ct <- length(x = time) == 1L
    y <- as.matrix(x = data[, observed, drop = FALSE])
    if (!is.null(x = model@matrices$mu)) {
      # the means are parameters
      y <- sweep(
        x = y,
        MARGIN = 2,
        STATS = colMeans(x = y, na.rm = TRUE)
      )
    }
    gap <- if (ct) {
      stats::median(x = diff(x = data[[time]]), na.rm = TRUE)
    } else {
      1
    }
    noise <- Variances(block = "psi")
    if (any(model@matrices$theta_d@free)) {
      noise <- noise + 2 * Variances(block = "theta")
    }
    error <- sqrt(
      x = min(noise) / (max(colSums(x = y^2, na.rm = TRUE)) * gap)
    )
    root <- eigen(x = beta, only.values = TRUE)$values
    margin <- if (ct) {
      -max(Re(z = root))
    } else {
      1 - max(Mod(z = root))
    }
    # without a stationary initial condition, `effects` may be unstable
    stationary <- !is.null(x = model@algebras$sigma0_column) ||
      !is.null(x = model@algebras$mu0)
    if (!stationary) {
      margin <- Inf
    }
    min(0.2 * margin, 5 * error) / 1000
  }
  out <- tryCatch(
    expr = Rule(),
    error = function(e) {
      NA_real_
    }
  )
  if (length(x = out) != 1L || !is.finite(x = out)) {
    out <- largest
  }
  min(largest, max(smallest, out))
}
