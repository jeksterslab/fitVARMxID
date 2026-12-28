.FitVARMxIDModelName <- function(id,
                                 ct) {
  # the name of the OpenMx model of one id; the characters that OpenMx
  # refuses in a name become `_` (two ids can get the same name:
  # each model is fitted alone, and the results are named by id)
  paste0(
    if (isTRUE(x = ct)) {
      "CTVAR_ID"
    } else {
      "DTVAR_ID"
    },
    gsub(
      pattern = "[][+!~?:*/^%<>=&|$.-]",
      replacement = "_",
      x = id
    )
  )
}
