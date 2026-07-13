### Focused tests for Stage 18.7.1 formatting validation repair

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

stopifnot(
  identical(
    captureError(set_alignment(original, c("left", "right", "center"))),
    paste0(
      "alignment must be NULL or a character vector of length one or ",
      "the number of data columns, containing only left, center, or right."
    )
  ),
  identical(
    captureError(set_display(original, c("string", "fixed", "general"))),
    paste0(
      "display must be NULL or a character vector of length one or the ",
      "number of data columns, containing only string, integer, fixed, ",
      "exponential, or general."
    )
  ),
  grepl(
    "unsupported specification",
    captureError(set_alignment(original, "r{2}")),
    fixed = TRUE
  ),
  grepl(
    "one value per data column",
    captureError(set_alignment(original, "rrr")),
    fixed = TRUE
  )
)
