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
  # the ids name the models, the output, and the saved files:
  # two ids that differ but print the same would be pooled
  ids <- unique(x = data[[id]][!missing_id])
  if (any(as.character(x = ids) == "")) {
    stop(
      "`id` has an empty value: give each id a name or a number."
    )
  }
  same <- duplicated(x = as.character(x = ids))
  if (any(same)) {
    stop(
      "`id` has values that differ but print the same: ",
      paste0(unique(x = as.character(x = ids)[same]), collapse = ", "),
      ". Give each id a distinct value, for example as an integer."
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
