### Characterisation tests for print.xtable argument validation
###
### These tests protect the existing errors, warnings, and argument
### adjustments extracted into internal helpers in Stage 5.

library(xtable)

assertIdentical <- function(actual, expected, label) {
  if (!identical(actual, expected)) {
    stop(label, " changed", call. = FALSE)
  }
}

captureError <- function(expr) {
  tryCatch(
    {
      force(expr)
      NULL
    },
    error = function(e) conditionMessage(e)
  )
}

captureWarning <- function(expr) {
  warningMessage <- NULL
  value <- withCallingHandlers(
    expr,
    warning = function(w) {
      warningMessage <<- conditionMessage(w)
      invokeRestart("muffleWarning")
    }
  )
  list(value = value, warning = warningMessage)
}

x <- xtable(data.frame(A = 1))

assertIdentical(
  captureError(print(x, type = c("latex", "html"),
                     print.results = FALSE)),
  'the condition has length > 1',
  "type length error"
)

assertIdentical(
  captureError(print(x, type = "text", print.results = FALSE)),
  '"type" must be in {"latex", "html"}',
  "type value error"
)

assertIdentical(
  captureError(print(x, table.placement = "x", print.results = FALSE)),
  '"table.placement" must contain only elements of {"h","t","b","p","!"}',
  "table placement error"
)

assertIdentical(
  captureError(print(x, caption.placement = "middle",
                     print.results = FALSE)),
  '"caption.placement" must be either {"bottom","top"}',
  "caption placement error"
)

margintable <- captureWarning(
  print(
    x,
    floating.environment = "margintable",
    table.placement = "ht",
    comment = FALSE,
    print.results = FALSE
  )
)

assertIdentical(
  margintable$warning,
  "margintable does not allow for table placement; setting table.placement to NULL",
  "margintable warning"
)

if (grepl("\\\\begin\\{margintable\\}\\[ht\\]", margintable$value)) {
  stop("margintable placement adjustment changed", call. = FALSE)
}

longtable <- captureWarning(
  print(
    x,
    tabular.environment = "longtable",
    floating = TRUE,
    comment = FALSE,
    print.results = FALSE
  )
)

assertIdentical(
  longtable$warning,
  'Attempt to use "longtable" with floating = TRUE. Changing to FALSE.',
  "longtable warning"
)

if (grepl("\\\\begin\\{table\\}", longtable$value)) {
  stop("longtable floating adjustment changed", call. = FALSE)
}
