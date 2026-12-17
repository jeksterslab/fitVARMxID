# seed of one attempt of one cell (simulation.md, "Seeds")
SeedCell <- function(taskid,
                     repid,
                     attempt,
                     tasks,
                     reps) {
  ((attempt - 1L) * tasks + (taskid - 1L)) * reps + repid
}
