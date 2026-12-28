# the checks of the spec, and the prediction for scale = TRUE
# `data` is from CollectUnits(), `summary` from SumUnits()
CheckUnits <- function(data,
                       summary) {
  scaled <- data[data$arm == "scaled", ]
  usable <- tapply(
    X = scaled$outcome == "usable",
    INDEX = list(paste(scaled$model, scaled$repid)),
    FUN = function(x) {
      length(x = unique(x = x)) == 1
    }
  )
  one <- data[data$unit == "x 1" & data$outcome != "usable", ]
  rows <- summary[summary$arm == "scaled", ]
  base <- rows[rows$unit == "x 1", ]
  base <- base[match(x = rows$model, table = base$model), ]
  regular <- rows$model != "dt-error-units"
  list(
    # series whose fit with scale = TRUE is usable in some units only
    scaled_differs = names(x = usable)[!usable],
    # fits at unit scale that are not usable, in any arm
    unit_scale = one[, c("model", "repid", "arm", "outcome", "boundary")],
    # largest relative difference of the reported -2LL and the filter
    reported = max(summary$reported, na.rm = TRUE),
    prediction = data.frame(
      rows[, c("model", "unit", "usable", "seconds")],
      # at most 2 of 200 not usable; dt-error: the rate at unit scale
      usable_ok = ifelse(
        test = regular,
        yes = rows$usable >= 0.99,
        no = abs(x = rows$usable - base$usable) <= 0.01
      ),
      seconds_ok = rows$seconds <= 1.1 * base$seconds
    )
  )
}
