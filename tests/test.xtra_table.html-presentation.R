### HTML presentation hooks and exponent formatting

library(xtable)

exponentTable = xtra_table(data.frame(value = c(1.2e-5, 3.4e6))) |>
  set_display("exponential") |>
  format_digits(1) |>
  set_html_math_style_exponents("UTF-8")

exponentHtml = unclass(render_html(exponentTable))
stopifnot(grepl("1.2 × 10⁻⁵", exponentHtml, fixed = TRUE))
stopifnot(grepl("3.4 × 10⁶", exponentHtml, fixed = TRUE))

ruleTable = xtra_table(data.frame(a = 1:3, b = 4:6)) |>
  set_horizontal_rules(c(-1, 0, 1, 3), style = "booktabs") |>
  set_html_table_attributes(c(class = "custom-table"))

ruleHtml = unclass(render_html(ruleTable))
stopifnot(grepl(
  '<table class="xtra-rule-top xtra-rule-heading-bottom xtra-rules-booktabs custom-table">',
  ruleHtml,
  fixed = TRUE
))
stopifnot(grepl('<tr class="xtra-rule-after">', ruleHtml, fixed = TRUE))

plainHtml = unclass(render_html(xtra_table(data.frame(a = 1:2))))
stopifnot(startsWith(plainHtml, "<table>"))
