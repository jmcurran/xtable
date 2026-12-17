### Renderer-independent xtra_table cell formatting

library(xtable)

formatCells = getFromNamespace(".xtraFormatCells", "xtable")
formatValue = getFromNamespace(".xtraFormatValue", "xtable")
formatLatexCells = getFromNamespace(".xtraFormatLatexCells", "xtable")
formatHtmlCells = getFromNamespace(".xtraFormatHtmlCells", "xtable")

sourceData = data.frame(
  label = c("A&B", NA),
  count = c(2L, NA_integer_),
  estimate = c(1.25, 2.5),
  scientific = c(1.2e-5, 3.4e6),
  general = c(1234, 0.01234),
  stringsAsFactors = FALSE
)

digits = matrix(
  c(
    0L, 0L, 1L, 2L, 3L,
    0L, 0L, 2L, 1L, 2L
  ),
  nrow = 2L,
  byrow = TRUE
)

table = xtra_table(sourceData) |>
  set_display(c("string", "integer", "fixed", "exponential", "general")) |>
  format_digits(digits) |>
  set_missing_value("missing")

raw = formatCells(table)

stopifnot(
  identical(dim(raw), c(2L, 5L)),
  identical(raw[, 1L], c("A&B", "missing")),
  identical(raw[, 2L], c("2", "missing")),
  identical(raw[, 3L], c(
    formatC(1.25, format = "f", digits = 1L),
    formatC(2.5, format = "f", digits = 2L)
  )),
  identical(raw[, 4L], c(
    formatC(1.2e-5, format = "e", digits = 2L),
    formatC(3.4e6, format = "e", digits = 1L)
  )),
  identical(raw[, 5L], c(
    formatC(1234, format = "g", digits = 3L),
    formatC(0.01234, format = "g", digits = 2L)
  ))
)

stopifnot(
  identical(formatValue("text", "string", 0L), "text"),
  identical(formatValue(3L, "integer", 0L), formatC(3, format = "d")),
  identical(formatValue(1.25, "fixed", 2L), formatC(1.25, format = "f", digits = 2L)),
  identical(formatValue(1.25, "exponential", 2L), formatC(1.25, format = "e", digits = 2L)),
  identical(formatValue(1.25, "general", 2L), formatC(1.25, format = "g", digits = 2L))
)

latexCells = formatLatexCells(table)
htmlCells = formatHtmlCells(table)

stopifnot(
  identical(latexCells[1L, 1L], "A\\&B"),
  identical(htmlCells[1L, 1L], "A&amp;B"),
  identical(latexCells[2L, 1L], "missing"),
  identical(htmlCells[2L, 1L], "missing")
)

utf8Table = table |>
  set_math_style_exponents("UTF-8")

stopifnot(
  identical(
    formatLatexCells(utf8Table)[, 4L],
    formatHtmlCells(utf8Table)[, 4L]
  )
)
