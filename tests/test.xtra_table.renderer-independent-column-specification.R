### Renderer-independent column specifications

library(xtable)

captureError = function(expression) {
  tryCatch(
    expression,
    error = function(condition) conditionMessage(condition)
  )
}

columns = xtra_table(data.frame(a = 1:2, b = 3:4, c = 5:6)) |>
  omit_row_names()

shared = set_column_specification(columns, "|l|c|r|")
latexSpecific = set_latex_alignment(columns, "|l|c|r|")
htmlSpecific = set_html_column_specification(columns, "|l|c|r|")

stopifnot(identical(
  shared$renderers$latex$alignment,
  "|l|c|r|"
))
stopifnot(identical(
  shared$renderers$html$columnSpecification,
  htmlSpecific$renderers$html$columnSpecification
))
stopifnot(identical(
  unclass(render_latex(shared)),
  unclass(render_latex(latexSpecific))
))
stopifnot(identical(
  unclass(render_html(shared)),
  unclass(render_html(htmlSpecific))
))

latexFirst = unclass(render_latex(shared))
htmlSecond = unclass(render_html(shared))
htmlFirst = unclass(render_html(shared))
latexSecond = unclass(render_latex(shared))

stopifnot(identical(latexFirst, latexSecond))
stopifnot(identical(htmlFirst, htmlSecond))

cleared = set_column_specification(shared, NULL)
stopifnot(is.null(cleared$renderers$latex$alignment))
stopifnot(is.null(cleared$renderers$html$columnSpecification))

rowNames = xtra_table(data.frame(a = 1:2, b = 3:4)) |>
  set_column_specification("l|c|r")
stopifnot(identical(rowNames$renderers$latex$alignment, "l|c|r"))
stopifnot(identical(
  rowNames$renderers$html$columnSpecification$alignment,
  c("left", "center", "right")
))

invalidLength = captureError(set_column_specification(columns, "l|c"))
stopifnot(grepl("one l, c, or r code per displayed column", invalidLength, fixed = TRUE))

nonPortable = captureError(set_column_specification(columns, "|l|X|X|"))
stopifnot(grepl("one l, c, or r code per displayed column", nonPortable, fixed = TRUE))

stopifnot(identical(
  set_latex_alignment(columns, "|l|X|X|")$renderers$latex$alignment,
  "|l|X|X|"
))
