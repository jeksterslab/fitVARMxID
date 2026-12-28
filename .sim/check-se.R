# Rscript check-se.R [new cells] [old cells] [result]; run from .sim/
# Spec 2026-12-26-se-check: the standard errors of `effects` of `ct` fitted
# with center = FALSE, in two runs, against the base R Kalman filter.
# It fits nothing with OpenMx.
argv <- commandArgs(trailingOnly = TRUE)
for (file in list.files(path = "fun", pattern = "\\.R$", full.names = TRUE)) {
  source(file = file)
}
Arg <- function(i, default) {
  if (length(x = argv) >= i) {
    argv[i]
  } else {
    default
  }
}
new_dir <- Arg(i = 1, default = "output/layer2")
old_dir <- Arg(i = 2, default = "output/layer2-singular-covariance")
result <- Arg(i = 3, default = "results/se-check.Rds")
cores <- as.integer(x = Sys.getenv(x = "SLURM_CPUS_PER_TASK", unset = "1"))
controls <- 30L
tolerance <- 0.01
files <- list.files(path = new_dir, pattern = "^ct-[0-9]+\\.Rds$")
stopifnot(length(x = files) > 0, all(file.exists(file.path(old_dir, files))))
Effects <- function(x) {
  x[grepl(pattern = "^beta\\[", x = names(x = x))]
}
# the standard errors of effects of both fits of both runs
Cell <- function(file) {
  new <- readRDS(file = file.path(new_dir, file))
  old <- readRDS(file = file.path(old_dir, file))
  stopifnot(new$seed == old$seed)
  list(
    file = file,
    repid = new$repid,
    seed = new$seed,
    condition = new$condition,
    center = new$fits$center$est,
    intercept = new$fits$intercept$est,
    m2ll = new$fits$center$diagnostics$minus2ll[1],
    se = cbind(
      new_intercept = Effects(x = new$fits$intercept$se),
      old_intercept = Effects(x = old$fits$intercept$se),
      new_center = Effects(x = new$fits$center$se),
      old_center = Effects(x = old$fits$center$se)
    )
  )
}
cells <- lapply(X = files, FUN = Cell)
complete <- vapply(
  X = cells,
  FUN = function(x) {
    nrow(x = x$se) > 0 && all(is.finite(x = x$se))
  },
  FUN.VALUE = logical(length = 1)
)
cells <- cells[complete]
moved <- vapply(
  X = cells,
  FUN = function(x) {
    max(abs(x = log(x = x$se[, "new_intercept"] / x$se[, "old_intercept"])))
  },
  FUN.VALUE = numeric(length = 1)
)
affected <- which(x = moved > tolerance)
control <- utils::head(x = which(x = moved <= tolerance), n = controls)
cat(
  "series:",
  length(x = cells),
  "affected:",
  length(x = affected),
  "control:",
  length(x = control),
  "\n"
)
# the reference: the Hessian of the filter at the best estimates, with the
# difference step of FilterSE() times `factor`
Hessian <- function(at,
                    fn,
                    value,
                    factor) {
  step <- vapply(
    X = seq_along(along.with = at),
    FUN = function(i) {
      h <- 1e-3 * max(abs(x = at[i]), 0.1)
      up <- replace(x = at, list = i, values = at[i] + h)
      down <- replace(x = at, list = i, values = at[i] - h)
      0.01 * sqrt(x = 2 * h^2 / max(fn(up) - 2 * value + fn(down), 0))
    },
    FUN.VALUE = numeric(length = 1)
  )
  out <- stats::setNames(
    object = rep(x = NA_real_, times = length(x = at)),
    nm = names(x = at)
  )
  if (all(is.finite(x = step))) {
    out[] <- tryCatch(
      expr = {
        hessian <- stats::optimHess(
          par = at,
          fn = fn,
          control = list(ndeps = factor * step)
        )
        diag(x = chol2inv(x = chol(x = 0.5 * hessian)))^0.5
      },
      error = function(e) {
        NA_real_
      }
    )
  }
  out
}
One <- function(i) {
  cell <- cells[[i]]
  condition <- cell$condition
  k <- condition$k
  set.seed(seed = cell$seed)
  data <- SimulateCell(condition = condition)
  y <- as.matrix(x = data[, paste0("y", seq_len(length.out = k))])
  gaps <- diff(x = data$time)
  reference <- Reference(
    data = data,
    condition = condition,
    est = list(cell$center)
  )
  name <- ParameterNames(condition = condition)
  Along <- function(x) {
    Kalman(
      par = Matrices(
        x = stats::setNames(object = x, nm = name),
        k = k,
        ct = TRUE
      ),
      y = y,
      gaps = gaps,
      ct = TRUE
    )
  }
  steps <- vapply(
    X = c(half = 0.5, double = 2),
    FUN = function(factor) {
      Effects(
        x = Hessian(
          at = reference$est,
          fn = Along,
          value = reference$m2ll,
          factor = factor
        )
      )
    },
    FUN.VALUE = numeric(length = k^2)
  )
  data.frame(
    repid = cell$repid,
    group = if (i %in% affected) {
      "affected"
    } else {
      "control"
    },
    parameter = rownames(x = cell$se),
    cell$se,
    reference = Effects(x = reference$se),
    reference_half = steps[, "half"],
    reference_double = steps[, "double"],
    # the data are those of the cell if the filter gives the -2LL of the fit
    m2ll_fit = cell$m2ll,
    m2ll_filter = reference$fits[1],
    m2ll_reference = reference$m2ll,
    distance = max(abs(x = reference$est - cell$center[name])),
    row.names = NULL
  )
}
rows <- parallel::mclapply(
  X = c(affected, control),
  FUN = One,
  mc.cores = cores,
  mc.preschedule = FALSE
)
failed <- !vapply(
  X = rows,
  FUN = is.data.frame,
  FUN.VALUE = logical(length = 1)
)
if (any(failed)) {
  print(x = rows[failed])
}
table <- do.call(what = "rbind", args = rows[!failed])
runs <- c("new_intercept", "old_intercept", "new_center", "old_center")
for (run in c(runs, "reference_half", "reference_double")) {
  table[[paste0("log_", run)]] <- log(x = table[[run]] / table$reference)
}
Largest <- function(x) {
  max(abs(x = x), na.rm = TRUE)
}
# per series: the largest |log ratio| to the reference
series <- stats::aggregate(
  x = table[, paste0("log_", c(runs, "reference_half", "reference_double"))],
  by = table[, c("group", "repid")],
  FUN = Largest
)
series$m2ll_gap <- stats::aggregate(
  x = abs(x = table$m2ll_fit - table$m2ll_filter),
  by = table[, c("group", "repid")],
  FUN = max
)$x
groups <- stats::aggregate(
  x = series[, -(1:2)],
  by = series[, "group", drop = FALSE],
  FUN = Largest
)
# what the affected series share: the units and the intercepts
shared <- do.call(
  what = "rbind",
  args = lapply(
    X = c(affected, control),
    FUN = function(i) {
      cell <- cells[[i]]
      alpha <- cell$intercept[
        grepl(pattern = "^alpha\\[", x = names(x = cell$intercept))
      ]
      data.frame(
        repid = cell$repid,
        affected = i %in% affected,
        moved = moved[i],
        alpha_max = max(abs(x = alpha)),
        mu_max = max(abs(x = cell$center[
          grepl(pattern = "^mu\\[", x = names(x = cell$center))
        ]))
      )
    }
  )
)
dir.create(path = dirname(path = result), showWarnings = FALSE)
saveRDS(
  object = list(
    table = table,
    series = series,
    groups = groups,
    shared = shared,
    failed = sum(failed),
    tolerance = tolerance,
    new = new_dir,
    old = old_dir,
    date = Sys.Date()
  ),
  file = result,
  compress = "xz"
)
options(width = 200)
cat("\nlargest |log ratio| of a standard error of effects to the reference\n")
print(x = groups, row.names = FALSE, digits = 3)
cat("\nper series\n")
print(x = series, row.names = FALSE, digits = 3)
cat("\nthe series\n")
print(x = shared, row.names = FALSE, digits = 3)
cat("\nfailed:", sum(failed), "of", length(x = rows), "\n")
