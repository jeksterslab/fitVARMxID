# evaluates `expr` in a forked child that is killed after `limit` seconds:
# R cannot interrupt OpenMx. A child that crashes does not stop the block.
# A list: `status` ("done", "limit", or "crash") and `value`
Limited <- function(expr,
                    limit) {
  job <- parallel::mcparallel(expr = expr, mc.set.seed = FALSE)
  end <- proc.time()[["elapsed"]] + limit
  out <- NULL
  repeat {
    left <- end - proc.time()[["elapsed"]]
    if (left <= 0 || !is.null(x = out)) {
      break
    }
    # NULL: nothing yet; a list with NULL: the child ended with no result
    out <- parallel::mccollect(jobs = job, wait = FALSE, timeout = left)
  }
  if (is.null(x = out)) {
    tools::pskill(pid = job$pid, signal = tools::SIGKILL)
    status <- "limit"
  } else if (is.null(x = out[[1]])) {
    status <- "crash"
  } else {
    status <- "done"
  }
  # no zombie is left
  suppressWarnings(expr = parallel::mccollect(jobs = job))
  list(
    status = status,
    value = if (status == "done") {
      out[[1]]
    }
  )
}
