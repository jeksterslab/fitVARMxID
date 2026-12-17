# one row per array element: its taskid and range of repid
Blocks <- function(reps,
                   block_size) {
  out <- lapply(
    X = seq_along(along.with = block_size),
    FUN = function(taskid) {
      from <- seq.int(from = 1L, to = reps, by = block_size[taskid])
      data.frame(
        taskid = taskid,
        from = from,
        to = pmin(from + block_size[taskid] - 1L, reps)
      )
    }
  )
  do.call(what = "rbind", args = out)
}
