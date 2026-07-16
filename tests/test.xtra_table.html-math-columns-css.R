### Math-aware HTML text, portable column specifications, and custom CSS

library(xtable)

stopifnot(xtable:::.xtraIsCompleteInlineMath("$x < y$"))
stopifnot(xtable:::.xtraIsCompleteInlineMath("\\(x < y\\)"))
stopifnot(!xtable:::.xtraIsCompleteInlineMath("x < y"))
stopifnot(identical(
  xtable:::.xtraEscapeHtmlText(c("$x < y$", "A < B")),
  c("$x \\lt{} y$", "A &lt; B")
))
stopifnot(identical(
  xtable:::.xtraEscapeHtmlText("$a > b$"),
  "$a \\gt{} b$"
))

mathTable = xtra_table(data.frame(
  expression = c("$x < y$", "$a > b$", "$A \\& B$", "$\\alpha + \\beta$")
))
mathHtml = unclass(render_html(mathTable))
stopifnot(grepl("$x \\lt{} y$", mathHtml, fixed = TRUE))
stopifnot(grepl("$a \\gt{} b$", mathHtml, fixed = TRUE))
stopifnot(grepl("$A \\& B$", mathHtml, fixed = TRUE))
stopifnot(grepl("$\\alpha + \\beta$", mathHtml, fixed = TRUE))
stopifnot(!grepl("&amp;lt;", mathHtml, fixed = TRUE))
stopifnot(!grepl("&amp;gt;", mathHtml, fixed = TRUE))

ordinaryHtml = unclass(render_html(xtra_table(data.frame(value = "A < B & C > D"))))
stopifnot(grepl("A &lt; B &amp; C &gt; D", ordinaryHtml, fixed = TRUE))

plainColumnHtml = unclass(render_html(xtra_table(data.frame(a = 1, b = 2))))
stopifnot(!grepl("xtra-rule-left", plainColumnHtml, fixed = TRUE))
stopifnot(!grepl("xtra-rule-right", plainColumnHtml, fixed = TRUE))

columnTable = xtra_table(data.frame(a = "left", b = "centre", c = 3)) |>
  set_html_column_specification("|l|l|c|r|")
columnHtml = unclass(render_html(columnTable))
stopifnot(grepl(
  'scope="row" class="xtra-rule-left" style="text-align: left;"',
  columnHtml,
  fixed = TRUE
))
stopifnot(grepl(
  'scope="col" class="xtra-rule-left" style="text-align: left;"',
  columnHtml,
  fixed = TRUE
))
stopifnot(grepl(
  'scope="col" class="xtra-rule-left xtra-rule-right" style="text-align: right;"',
  columnHtml,
  fixed = TRUE
))
stopifnot(grepl(
  'scope="col" class="xtra-rule-left" style="text-align: center;"',
  columnHtml,
  fixed = TRUE
))
stopifnot(grepl('class="xtra-rule-left" style="text-align: center;"', columnHtml, fixed = TRUE))
stopifnot(grepl('class="xtra-rule-left xtra-rule-right" style="text-align: right;"', columnHtml, fixed = TRUE))

cssText = paste(
  "#plain thead { background: transparent; }",
  "#plain th { font-weight: normal; }",
  "#plain tbody tr:nth-child(even) { background: #f3f3f3; }",
  sep = "\n"
)
cssTable = xtra_table(data.frame(a = 1:2)) |>
  set_label("plain") |>
  set_html_css(cssText)
cssHtml = unclass(render_html(cssTable))
stopifnot(startsWith(cssHtml, paste0("<style>\n", cssText, "\n</style>\n<table id=\"plain\">")))

captureError = function(expr) {
  tryCatch({ force(expr); NULL }, error = function(e) conditionMessage(e))
}
stopifnot(identical(
  captureError(set_html_column_specification(xtra_table(data.frame(a = 1, b = 2)), "l|r")),
  paste0(
    "specification must contain one l, c, or r code per displayed column, ",
    "including the row-name column when row names are shown, with optional ",
    "vertical bars."
  )
))
stopifnot(identical(
  captureError(set_html_css(xtra_table(data.frame(a = 1)), "")),
  "css must be NULL or a single non-empty character value."
))
