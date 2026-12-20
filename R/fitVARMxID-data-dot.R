.FitVARMxIDData <- function(data,
                            id) {
  # the data as a plain data frame (a tibble or a data.table keeps its
  # own `[`), with one warning for the rows without an id
  data <- as.data.frame(x = data)
  missing_id <- is.na(x = data[[id]])
  if (all(missing_id)) {
    stop(
      "No IDs found in `data`."
    )
  }
  if (any(missing_id)) {
    warning(
      sum(missing_id),
      " rows of `data` with a missing `id` are not used.",
      call. = FALSE
    )
  }
  data
}
