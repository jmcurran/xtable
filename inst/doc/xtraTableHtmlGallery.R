library(xtable)
oldOptions = options(xtra_table.output = "html")
knitr::opts_chunk$set(collapse = TRUE, comment = "#>")

data(tli)
xtra_table(tli[1:6, ])

sourceMatrix = matrix(
  c(1.254, 0.748, 2.106, 0.315, 1.912, 0.441),
  nrow = 3,
  byrow = TRUE,
  dimnames = list(
    c("Intercept", "Slope", "Residual"),
    c("Estimate", "Standard error")
  )
)

xtra_table(sourceMatrix) |>
  format_digits(3)

alignmentData = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.254, 0.748),
  note = c("baseline", "change")
)

xtra_table(alignmentData) |>
  set_alignment(c("left", "center", "right"))

xtra_table(alignmentData) |>
  set_display(c("string", "fixed", "string")) |>
  format_digits(c(0, 1, 0))

xtra_table(alignmentData) |>
  set_display(c("string", "fixed", "string")) |>
  format_digits(c(0, 4, 0))

exponentData = data.frame(
  quantity = c("Small", "Large"),
  value = c(1.234e-7, 5.678e8)
)

xtra_table(exponentData) |>
  set_display(c("string", "exponential")) |>
  format_digits(c(0, 2)) |>
  set_html_math_style_exponents("UTF-8")

xtra_table(sourceMatrix) |>
  format_digits(2) |>
  set_html_column_specification("|l|c|") |>
  set_html_css("
    .xtra-rule-left { border-left: 2px solid #555; }
    .xtra-rule-right { border-right: 2px solid #555; }
  ")

xtra_table(sourceMatrix) |>
  format_digits(2) |>
  set_horizontal_rules(c(-1, 0, 1, 3), style = "booktabs") |>
  set_html_table_attributes(c(class = "xtra-custom-rules"))

xtra_table(alignmentData) |>
  format_digits(c(0, 2, 0)) |>
  set_label("custom-presentation") |>
  set_html_css("
    #custom-presentation thead { background: transparent; }
    #custom-presentation th { font-weight: normal; }
    #custom-presentation tbody tr:nth-child(even) { background: #f3f3f3; }
    #custom-presentation tbody tr:nth-child(2) td:nth-child(3) {
      background: #fff1a8;
    }
  ")

xtra_table(sourceMatrix) |>
  format_digits(2) |>
  add_heading_row(
    labels = c("", "Model summary"),
    spans = c(1, 2),
    position = "before"
  ) |>
  set_caption("Illustrative model summary") |>
  set_label("model-summary") |>
  set_html_table_attributes(c(
    class = "xtra-compact",
    `aria-label` = "Illustrative model summary"
  ))

mathData = data.frame(
  term = c("Intercept", "Slope"),
  `$\\hat{\\beta}$` = c("$\\alpha$", "$x^2$"),
  check.names = FALSE
)

xtra_table(mathData)

problemData = data.frame(
  description = c("Less than", "Greater than", "Ampersand"),
  expression = c("$x < y$", "$a > b$", "$A \\& B$"),
  check.names = FALSE
)

xtra_table(problemData)

options(oldOptions)
