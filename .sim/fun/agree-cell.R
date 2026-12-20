# the Kalman filter checks of one cell on disk; its data come from its seed.
# Not for method = "ols" or bias_correct = TRUE: other estimators
AgreeCell <- function(taskid,
                      repid,
                      cells,
                      dir,
                      args) {
  name <- args$conditions[taskid]
  file <- sprintf(fmt = "%s-%05d.Rds", name, repid)
  if (!file.exists(file.path(dir, file)) || args$overwrite) {
    start <- proc.time()[["elapsed"]]
    cell <- readRDS(file = file.path(cells, file))
    set.seed(seed = cell$seed)
    data <- SimulateCell(condition = cell$condition)
    use <- which(
      x = !(names(x = cell$fits) %in% c("ols", "small", "alone")) &
        vapply(
          X = cell$fits,
          FUN = function(fit) {
            is.na(x = fit$failure)
          },
          FUN.VALUE = logical(length = 1)
        )
    )
    out <- do.call(
      what = "rbind",
      args = lapply(
        X = use,
        FUN = function(j) {
          fit <- cell$fits[[j]]
          cbind(
            data.frame(
              model = name,
              repid = repid,
              method = names(x = cell$fits)[j],
              id = fit$id
            ),
            Agree(
              est = fit$est,
              m2ll = fit$diagnostics$minus2ll[1],
              data = data[data$id == fit$id, ],
              condition = Person(condition = cell$condition, id = fit$id)
            )
          )
        }
      )
    )
    out$seconds <- proc.time()[["elapsed"]] - start
    saveRDS(object = out, file = file.path(dir, paste0(file, ".tmp")))
    file.rename(
      from = file.path(dir, paste0(file, ".tmp")),
      to = file.path(dir, file)
    )
  }
  invisible(x = file)
}
