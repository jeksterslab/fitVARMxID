.FitVARMxIDParnames <- function(object) {
  # names of the reported parameters (`parameter_vec`), shared by all ids;
  # from the first model that was built, else (every id skipped)
  # from a model built for the first id
  built <- vapply(
    X = object$model,
    FUN = inherits,
    FUN.VALUE = logical(length = 1),
    what = "MxModel"
  )
  if (any(built)) {
    model <- object$model[[which(x = built)[1]]]
  } else {
    args <- object$args
    ids <- sort(
      x = unique(x = args$data[[args$id]])
    )
    args <- .FitVARMxIDPerID(
      args = args,
      keep = 1L,
      n = length(x = ids)
    )
    args$data <- args$data[
      which(x = args$data[[args$id]] == ids[1]), ,
      drop = FALSE
    ]
    model <- do.call(
      what = .FitVARMxIDBuildModelID,
      args = args[names(x = formals(fun = .FitVARMxIDBuildModelID))]
    )[[1]]
  }
  dimnames(x = model@algebras$parameter_vec)[[1]]
}
