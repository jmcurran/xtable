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

rowInclusiveAlignment = set_alignment(
  original,
  c("left", "right", "center")
)
rowInclusiveDisplay = set_display(
  original,
  c("string", "fixed", "general")
)
compactRowInclusiveAlignment = set_alignment(original, "rrr")

stopifnot(
  identical(
    as.character(rowInclusiveAlignment$format$alignment),
    c("right", "center")
  ),
  identical(
    attr(rowInclusiveAlignment$format$alignment, "rowNameAlignment"),
    "left"
  ),
  identical(
    rowInclusiveDisplay$format$display,
    c("fixed", "general")
  ),
  identical(
    as.character(compactRowInclusiveAlignment$format$alignment),
    c("right", "right")
  ),
  identical(
    attr(compactRowInclusiveAlignment$format$alignment, "rowNameAlignment"),
    "right"
  ),
  grepl(
    "unsupported specification",
    captureError(set_alignment(original, "r{2}")),
    fixed = TRUE
  )
)
