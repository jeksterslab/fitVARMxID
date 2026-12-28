# one replication of one model of Layer 3: every unit and arm on the same
# series, then the reference; a cell on disk is skipped
RunCellUnits <- function(taskid,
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
    data <- SimulateCell(condition = condition)
    data$id <- 1
    units <- Units(ct = condition$ct)
    arms <- Arms(condition = condition)
    # the order of the arms rotates, so that the timing is fair
    turn <- (seq_along(along.with = arms) + repid - 2L) %% length(x = arms)
    grid <- expand.grid(
      arm = names(x = arms)[turn + 1L],
      unit = seq_len(length.out = nrow(x = units)),
      stringsAsFactors = FALSE
    )
    fits <- lapply(
      X = seq_len(length.out = nrow(x = grid)),
      FUN = function(i) {
        FitUnits(
          data = data,
          condition = condition,
          unit = units[grid$unit[i], ],
          arm = arms[[grid$arm[i]]],
          seed = seed,
          limit = args$limit
        )
      }
    )
    start <- proc.time()[["elapsed"]]
    reference <- Reference(
      data = data,
      condition = condition,
      est = lapply(
        X = fits,
        FUN = function(x) {
          x$est
        }
      )
    )
    reference$seconds <- proc.time()[["elapsed"]] - start
    grid$unit <- units$unit[grid$unit]
    saveRDS(
      object = list(
        model = name,
        taskid = taskid,
        repid = repid,
        seed = seed,
        crashed = crashed,
        grid = grid,
        fits = fits,
        reference = reference,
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
