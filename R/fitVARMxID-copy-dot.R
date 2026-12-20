.FitVARMxIDCopy <- function(model,
                            id,
                            data,
                            values,
                            ct) {
  # the model of another id, from a model built in full:
  # `values` is a named list, one element per matrix with its own values;
  # NULL when OpenMx does not accept the name or the data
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
  name <- paste0(
    if (isTRUE(x = ct)) {
      "CTVAR_ID"
    } else {
      "DTVAR_ID"
    },
    id
  )
  tryCatch(
    expr = {
      # mxModel() does not check the new name of an existing model
      OpenMx::imxVerifyName(
        name = name,
        stackNumber = 0
      )
      OpenMx::mxModel(
        model = model,
        name = name,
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
