.FitVARMxIDBetaStable <- function(beta,
                                  k,
                                  statenames,
                                  ct,
                                  psi) {
  # `stable = TRUE`: replaces the free `beta` matrix of .FitVARMxIDBeta()
  # by free parameters that map to a stable `beta` (an algebra);
  # DT: spectral radius below one; CT: eigenvalues with negative real parts.
  # A full pattern uses the reparameterization
  # (DT: Ansley and Kohn, beta = L B solve(t(C)) solve(L),
  # with L = t(chol(psi)) and t(C) C = I + B t(B);
  # CT: the Lyapunov form beta = (-psi / 2 + M) solve(V),
  # with V positive definite (LDL, softplus) and M skew-symmetric);
  # a diagonal or triangular pattern uses the closed form
  # (the diagonal is tanh(b) in DT and -softplus(b) in CT;
  # the eigenvalues of a triangular matrix are its diagonal).
  # `psi`: the starting value of psi (for the starting values only).
  # beta_vec keeps the names beta[i,j] of the free elements.
  mat <- beta$beta
  free <- mat$free
  values <- mat$values
  labels <- mat$labels
  if (!any(free)) {
    out <- beta
  } else {
    active <- free | values != 0
    triangular <- !any(active[upper.tri(x = active)]) ||
      !any(active[lower.tri(x = active)])
    full <- all(free)
    if (!full && !triangular) {
      stop(
        "`stable = TRUE` needs a full, diagonal, ",
        "or triangular pattern in `free$effects`."
      )
    }
    iden <- OpenMx::mxMatrix(
      type = "Iden",
      nrow = k,
      ncol = k,
      name = "beta_iden"
    )
    Labels <- function(prefix,
                       keep) {
      out <- matrix(
        data = NA_character_,
        nrow = k,
        ncol = k
      )
      idx <- which(x = keep, arr.ind = TRUE)
      out[idx] <- paste0(prefix, "_", idx[, 1], "_", idx[, 2])
      out
    }
    if (full && !triangular) {
      if (isTRUE(x = ct)) {
        # V solves beta V + V t(beta) + psi = 0; M = beta V + psi / 2
        v <- matrix(
          data = -solve(
            a = kronecker(X = values, Y = diag(x = k)) +
              kronecker(X = diag(x = k), Y = values),
            b = c(psi)
          ),
          nrow = k,
          ncol = k
        )
        v <- 0.5 * (v + t(x = v))
        m <- values %*% v + 0.5 * psi
        ldl <- .MxHelperLDL(
          x = v
        )
        strict <- lower.tri(x = v)
        extra <- list(
          iden,
          OpenMx::mxMatrix(
            type = "Full",
            nrow = k,
            ncol = 1,
            free = TRUE,
            values = ldl$uc_d,
            labels = paste0("beta_vd_", seq_len(length.out = k)),
            name = "beta_vd"
          ),
          OpenMx::mxMatrix(
            type = "Full",
            nrow = k,
            ncol = k,
            free = strict,
            values = ldl$s_l * strict,
            labels = Labels(prefix = "beta_vl", keep = strict),
            name = "beta_vl"
          ),
          OpenMx::mxMatrix(
            type = "Full",
            nrow = k,
            ncol = k,
            free = strict,
            values = m * strict,
            labels = Labels(prefix = "beta_m", keep = strict),
            name = "beta_m"
          ),
          OpenMx::mxAlgebraFromString(
            algString = paste0(
              "(beta_iden + beta_vl) %*% ",
              "vec2diag((beta_vd + abs(beta_vd)) / 2 + ",
              "log(1 + exp(-abs(beta_vd)))) %*% ",
              "t(beta_iden + beta_vl)"
            ),
            name = "beta_v"
          )
        )
        alg <- "(-0.5 * psi + beta_m - t(beta_m)) %*% solve(beta_v)"
      } else {
        # B = solve(L) beta L t(C), C = chol(solve(L) Gamma0 t(solve(L)))
        psi_l <- t(x = chol(x = psi))
        psi_l_inv <- solve(a = psi_l)
        gamma0 <- matrix(
          data = solve(
            a = diag(x = k * k) - kronecker(X = values, Y = values),
            b = c(psi)
          ),
          nrow = k,
          ncol = k
        )
        gamma0 <- 0.5 * (gamma0 + t(x = gamma0))
        cmat <- chol(x = psi_l_inv %*% gamma0 %*% t(x = psi_l_inv))
        b <- psi_l_inv %*% values %*% psi_l %*% t(x = cmat)
        extra <- list(
          iden,
          OpenMx::mxMatrix(
            type = "Full",
            nrow = k,
            ncol = k,
            free = TRUE,
            values = b,
            labels = Labels(
              prefix = "beta_b",
              keep = matrix(data = TRUE, nrow = k, ncol = k)
            ),
            name = "beta_b"
          ),
          OpenMx::mxAlgebraFromString(
            algString = "chol(beta_iden + beta_b %*% t(beta_b))",
            name = "beta_cmat"
          ),
          OpenMx::mxAlgebraFromString(
            algString = "t(chol(psi))",
            name = "beta_psil"
          )
        )
        alg <- paste0(
          "beta_psil %*% beta_b %*% solve(t(beta_cmat)) %*% ",
          "solve(beta_psil)"
        )
      }
    } else {
      # closed form: the free and fixed elements off the diagonal
      # as given, the free diagonal through tanh (DT) or -softplus (CT),
      # the fixed diagonal as given (no round trip through the map,
      # which rounds a small fixed value to zero)
      raw <- values
      d <- diag(x = values)
      # starting values away from the limit; fixed values as given
      # (stable: see .FitVARMxIDBetaValues())
      open <- diag(x = free)
      d_fixed <- ifelse(test = open, yes = 0, no = d)
      # the unused (masked) raw diagonal of a fixed element: zero
      diag(x = raw) <- 0
      if (isTRUE(x = ct)) {
        d[open] <- pmin(d[open], -1e-3)
        diag(x = raw)[open] <- .MxHelperInvSoftplus(x = -d[open])
        fun <- paste0(
          "-1 * vec2diag((diag2vec(beta_r) + abs(diag2vec(beta_r))) / 2 + ",
          "log(1 + exp(-abs(diag2vec(beta_r)))))"
        )
      } else {
        d[open] <- pmin(pmax(d[open], -0.99), 0.99)
        diag(x = raw)[open] <- atanh(x = d[open])
        fun <- "vec2diag(tanh(diag2vec(beta_r)))"
      }
      extra <- list(
        OpenMx::mxMatrix(
          type = "Full",
          nrow = k,
          ncol = k,
          free = free,
          values = raw,
          labels = ifelse(
            test = free,
            yes = sub(pattern = "^beta_", replacement = "beta_r_", x = labels),
            no = NA_character_
          ),
          name = "beta_r"
        ),
        OpenMx::mxMatrix(
          type = "Full",
          nrow = k,
          ncol = k,
          values = 1 - diag(x = k),
          name = "beta_offmask"
        ),
        OpenMx::mxMatrix(
          type = "Full",
          nrow = k,
          ncol = k,
          values = diag(x = as.numeric(x = open), nrow = k),
          name = "beta_dmask"
        ),
        OpenMx::mxMatrix(
          type = "Full",
          nrow = k,
          ncol = k,
          values = diag(x = d_fixed, nrow = k),
          name = "beta_dfixed"
        )
      )
      alg <- paste0(
        "beta_r * beta_offmask + beta_dmask * ",
        fun,
        " + beta_dfixed"
      )
    }
    # the reported elements: the free elements of `free$effects`,
    # named beta[i,j] as with `stable = FALSE`
    idx <- which(x = free, arr.ind = TRUE)
    idx <- idx[!duplicated(x = labels[idx]), , drop = FALSE]
    names_vec <- paste0("beta[", idx[, 1], ",", idx[, 2], "]")
    out <- c(
      list(
        beta = OpenMx::mxAlgebraFromString(
          algString = alg,
          dimnames = list(
            statenames,
            statenames
          ),
          name = "beta"
        ),
        beta_vec = OpenMx::mxMatrix(
          type = "Full",
          nrow = length(x = names_vec),
          ncol = 1,
          labels = names_vec,
          dimnames = list(
            names_vec,
            "beta_vec"
          ),
          name = "beta_vec"
        ),
        a_mat = beta$a_mat
      ),
      extra
    )
  }
  out
}
