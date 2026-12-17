### Characterisation tests for the xtra_table constructor

library(xtable)

sourceData = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, 0.75),
  significant = c(TRUE, FALSE),
  check.names = FALSE,
  row.names = c("first", "second")
)

table = xtra_table(sourceData)

stopifnot(
  identical(class(table), "xtra_table"),
  identical(names(table), c("data", "table", "format", "renderers")),
  identical(table$data, sourceData),
  identical(dim(table$data), dim(sourceData)),
  identical(names(table$data), names(sourceData)),
  identical(rownames(table$data), rownames(sourceData))
)

stopifnot(
  identical(
    table$table,
    list(
      caption = NULL,
      label = NULL,
      includeRowNames = TRUE,
      includeColumnNames = TRUE,
      columnLabels = NULL,
      rowNameLabel = NULL,
      rules = list(positions = c(-1L, 0L, nrow(sourceData)), style = "standard"),
      rotateRowNames = FALSE,
      rotateColumnNames = FALSE,
      headingRows = list(),
      notes = list()
    )
  ),
  identical(
    table$format,
    list(
      alignment = NULL,
      digits = NULL,
      display = NULL,
      missingValue = ""
    )
  ),
  identical(table$renderers, list(latex = list(), html = list()))
)

sourceData$estimate[1] = 99
stopifnot(identical(table$data$estimate, c(1.25, 0.75)))

emptyRows = data.frame(a = numeric())
emptyRowsTable = xtra_table(emptyRows)
stopifnot(identical(dim(emptyRowsTable$data), c(0L, 1L)))

emptyColumns = data.frame(row.names = c("one", "two"))
emptyColumnsTable = xtra_table(emptyColumns)
stopifnot(identical(dim(emptyColumnsTable$data), c(2L, 0L)))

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

unsupportedMessage = paste(
  "x must be a data frame, matrix, one- or two-dimensional table,",
  "or time-series object."
)

stopifnot(
  identical(captureError(xtra_table(list(a = 1:2))), unsupportedMessage),
  identical(captureError(xtra_table(1:3)), unsupportedMessage)
)
