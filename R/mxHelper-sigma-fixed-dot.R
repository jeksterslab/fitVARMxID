#' Fixed Covariance Matrix (Internal)
#'
#' Builds a covariance matrix with no free elements, from `values`
#' or, when `values = NULL`, from `type`,
#' as `.MxHelperSigmaFromLDLMxMatrix()` does.
#' The model must hold the identity matrix `iden_name`.
#' No input checks: see `MxHelperSigmaFixed()`.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param p Positive integer.
#'   Number of rows and columns of the square matrix.
#' @param values Numeric matrix or `NULL`.
#'   Covariance matrix. If `NULL`, set by `type`.
#' @param row Character vector or `NULL`.
#'   Names of the variables (rows and columns).
#' @param name Character string.
#'   Name of the matrix or algebra.
#' @param iden_name Character string or `NULL`.
#'   Name of the identity matrix, which the model must hold.
#'   If `NULL`, `<name>_iden`.
#' @param type Character string or `NULL`.
#'   Covariance when `values = NULL`: `"zero"` (1e-10 times
#'   the identity), `"identity"`, or `"diffused"` (1e10 times
#'   the identity).
#'   The matrix holds these values exactly.
#'
#' @return Returns a named list of OpenMx matrices and algebras.
#'
#' @examples
#' .MxHelperSigmaFixed(
#'   p = 2,
#'   values = NULL,
#'   row = c("y1", "y2"),
#'   name = "sigma",
#'   iden_name = NULL,
#'   type = "identity"
#' )
#'
#' @family Covariance Matrix Functions
#' @keywords mxHelper internal
#' @noRd
.MxHelperSigmaFixed <- function(p,
                                values,
                                row,
                                name,
                                iden_name = NULL,
                                type) {
  if (is.null(x = values)) {
    if (is.null(x = type)) {
      stop("Argument `type` not provided.")
    }
    scalar <- switch(
      EXPR = type,
      zero = 1e-10,
      identity = 1,
      diffused = 1e10,
      stop("Unknown type: ", type)
    )
    values <- scalar * diag(x = p)
  }
  ldl <- .MxHelperLDL(x = values)
  out <- .MxHelperSigmaFromLDLFixed(
    p = p,
    d_values = ldl$uc_d,
    l_values = ldl$s_l,
    row = row,
    name = name,
    iden_name = iden_name
  )
  # the values as given, without the rounding of the decomposition
  out[[name]] <- OpenMx::mxMatrix(
    type = "Full",
    nrow = p,
    ncol = p,
    free = FALSE,
    values = values,
    name = name
  )
  out
}
