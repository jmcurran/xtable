### Classed rendered results and print-method tests

library(xtable)

data = data.frame(value = 1:2)

latex = render_latex(xtra_table(data))
html = render_html(xtra_table(data))

stopifnot(
  inherits(latex, "xtra_table_latex"),
  inherits(html, "xtra_table_html"),
  is.character(latex),
  is.character(html)
)

latexOutput = capture.output(returnedLatex <- print(latex))
htmlOutput = capture.output(returnedHtml <- print(html))

stopifnot(
  identical(paste(latexOutput, collapse = "\n"), unclass(latex)),
  identical(paste(htmlOutput, collapse = "\n"), unclass(html)),
  identical(returnedLatex, latex),
  identical(returnedHtml, html)
)

oldOption = getOption("xtra_table.floating")
on.exit(options(xtra_table.floating = oldOption), add = TRUE)

options(xtra_table.floating = FALSE)
nonFloating = render_latex(xtra_table(data))
stopifnot(
  !grepl("\\\\begin\\{table\\}", nonFloating),
  grepl("\\\\begin\\{tabular\\}", nonFloating)
)

options(xtra_table.floating = TRUE)
floating = render_latex(xtra_table(data))
stopifnot(grepl("\\\\begin\\{table\\}", floating))

explicitFloating = xtra_table(data) |>
  set_latex_floating(TRUE) |>
  render_latex()
options(xtra_table.floating = FALSE)
stopifnot(grepl("\\\\begin\\{table\\}", explicitFloating))
