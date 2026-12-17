### Focused tests for Stage 18.7.2 display validation repair

library(xtable)

original = xtra_table(
  data.frame(
    label = c("first", "second"),
    value = c(1.25, 2.50)
  )
)

captureError = function(expr) {
  tryCatch(
    {
      force(expr)
      NULL
    },
    error = function(e) {
      conditionMessage(e)
    }
  )
}

historicalDisplayError = paste0(
  "display must be NULL or a character vector of length one or the ",
  "number of data columns, containing only string, integer, fixed, ",
  "exponential, or general."
)

stopifnot(
  identical(
    captureError(set_display(original, "currency")),
    historicalDisplayError
  ),
  identical(
    captureError(set_display(original, c("string", "currency"))),
    historicalDisplayError
  ),
  grepl(
    "unsupported specification",
    captureError(set_display(original, "f{2}")),
    fixed = TRUE
  )
)
