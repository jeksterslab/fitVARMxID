## ---- test-fitVARMxID-openmx-check
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    message(text)
    testthat::test_that(
      desc = paste(text, "attached"),
      code = {
        testthat::expect_true(
          object = fitVARMxID:::.CheckOpenMx()
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "loaded but not attached"),
      code = {
        testthat::skip_on_cran()
        out <- suppressWarnings(
          expr = system2(
            command = file.path(R.home(component = "bin"), "Rscript"),
            args = c(
              "-e",
              shQuote(
                string = paste0(
                  "out <- tryCatch(fitVARMxID:::.CheckOpenMx(), ",
                  "error = function(e) conditionMessage(e)); ",
                  "cat(out)"
                )
              )
            ),
            stdout = TRUE,
            stderr = FALSE
          )
        )
        testthat::expect_true(
          object = any(grepl(pattern = "OpenMx must be attached", x = out))
        )
      }
    )
  },
  text = "test-fitVARMxID-openmx-check"
)
