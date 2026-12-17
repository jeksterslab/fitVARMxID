# one replication of one condition; a cell on disk is skipped
RunCell <- function(taskid,
                    repid,
                    dir,
                    args,
                    commit) {
  name <- args$conditions[taskid]
  file <- file.path(dir, sprintf(fmt = "%s-%05d.Rds", name, repid))
  marker <- paste0(file, ".running")
  if (!file.exists(file) || args$overwrite) {
    seed <- SeedCell(
      taskid = taskid,
      repid = repid,
      attempt = 1L,
      tasks = args$tasks,
      reps = args$reps
    )
    # a marker left by an earlier run: that run died in this cell
    crashed <- file.exists(marker)
    saveRDS(object = seed, file = marker)
    condition <- Condition(name = name)
    set.seed(seed = seed)
    data <- Simulate(condition = condition)
    fits <- lapply(
      X = condition$fits,
      FUN = function(x) {
        FitOne(data = data, condition = condition, args = x, seed = seed)
      }
    )
    saveRDS(
      object = list(
        condition = condition,
        taskid = taskid,
        repid = repid,
        seed = seed,
        crashed = crashed,
        fits = fits,
        versions = vapply(
          X = c("fitVARMxID", "simStateSpace", "OpenMx"),
          FUN = function(pkg) {
            as.character(x = utils::packageVersion(pkg = pkg))
          },
          FUN.VALUE = character(length = 1)
        ),
        commit = commit
      ),
      file = paste0(file, ".tmp"),
      compress = "xz"
    )
    file.rename(from = paste0(file, ".tmp"), to = file)
    unlink(x = marker)
  }
  invisible(x = file)
}
