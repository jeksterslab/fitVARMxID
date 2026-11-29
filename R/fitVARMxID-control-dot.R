.FitVARMxIDControl <- function() {
  # tolerances and settings of the fitting passes
  # and of the convergence check
  list(
    grad_tol = 1e-2,
    nd_tol = 1e-4,
    hess_tol_abs = 1e-8,
    hess_tol_rel = 1e-10,
    check_condition = FALSE,
    cond_max = 1e12,
    abs_bnd_tol = 1e-6,
    rel_bnd_tol = 1e-4,
    ok_codes = 0L,
    require_finite_fit = TRUE,
    factor = 10,
    relax_on_last = TRUE,
    relax_exclude = NULL,
    protect_lb_zero = TRUE,
    rerun_code6 = TRUE,
    relax_streak = 3,
    relax_min_attempt = 3,
    tries_start = 10,
    scale_start = 0.05
  )
}
