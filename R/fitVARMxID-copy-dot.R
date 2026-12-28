.FitVARMxIDCopy <- function(model,
                            id,
                            data,
                            values,
                            ct) {
  # the model of another id, from a model built in full:
  # `values` is a named list, one element per matrix with its own values;
  # NULL when OpenMx does not accept the data
  for (name in names(x = values)) {
    mat <- model@matrices[[name]]
    new <- matrix(
      data = as.double(x = values[[name]]),
      nrow = nrow(x = mat),
      ncol = ncol(x = mat),
      dimnames = dimnames(x = mat@values)
    )
    if (endsWith(x = name, suffix = "_l")) {
      # strictly lower triangular
      new[upper.tri(x = new, diag = TRUE)] <- 0
    }
    mat@values <- new
    model@matrices[[name]] <- mat
  }
  tryCatch(
    expr = {
      OpenMx::mxModel(
        model = model,
        name = .FitVARMxIDModelName(
          id = id,
          ct = ct
        ),
        OpenMx::mxData(
          observed = data,
          type = "raw"
        )
      )
    },
    error = function(e) {
      NULL
    }
  )
}
