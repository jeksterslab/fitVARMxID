# the condition of one person of dt-panel; the condition itself otherwise
Person <- function(condition,
                   id) {
  if (!is.null(x = condition$people)) {
    own <- condition$people[[as.integer(x = id)]]
    condition[names(x = own)] <- own
    condition["people"] <- list(NULL)
  }
  condition
}
