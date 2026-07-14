library(xtable)

rowEnd = " \\\\"
rawData = data.frame(
  text = c("Value_is $10^{-1}$", "plain & text"),
  number = c(5e5, 8e-4),
  check.names = FALSE,
  row.names = c("$y_{t-1}$", "row_2")
)
colnames(rawData) = c("$R^2$", "value_name")

base = xtra_table(rawData) |>
  set_display(c("string", "general")) |>
  format_digits(c(0, 2))

escaped = render_latex(base)
stopifnot(
  grepl("Value\\_is \\$10\\textasciicircum{}\\{-1\\}\\$", escaped, fixed = TRUE),
  grepl("plain \\& text", escaped, fixed = TRUE),
  grepl("\\$R\\textasciicircum{}2\\$", escaped, fixed = TRUE)
)

raw = base |>
  set_latex_sanitizers(
    text = identity,
    rowNames = identity,
    columnNames = identity
  )
rawOutput = render_latex(raw)
stopifnot(
  grepl("Value_is $10^{-1}$", rawOutput, fixed = TRUE),
  grepl("$y_{t-1}$", rawOutput, fixed = TRUE),
  grepl("$R^2$", rawOutput, fixed = TRUE)
)

custom = function(x) gsub("_", "\\_", x, fixed = TRUE)
customOutput = base |>
  set_latex_sanitizers(text = custom) |>
  render_latex()
stopifnot(grepl("Value\\_is $10^{-1}$", customOutput, fixed = TRUE))

exponents = xtra_table(data.frame(value = c(5e5, 8e-24))) |>
  set_display("general") |>
  format_digits(2)

inlineOutput = exponents |>
  set_latex_math_style_exponents("inline") |>
  render_latex()
stopifnot(grepl("$5 \\times 10^{5}$", inlineOutput, fixed = TRUE))

ensureOutput = exponents |>
  set_latex_math_style_exponents("ensuremath") |>
  render_latex()
stopifnot(grepl("\\ensuremath{5 \\times 10^{5}}", ensureOutput, fixed = TRUE))

utfOutput = exponents |>
  set_latex_math_style_exponents("UTF-8") |>
  render_latex()
stopifnot(grepl("5 × 10⁵", utfOutput, fixed = TRUE))

matrixDigits = matrix(c(0L, 1L, 2L, 3L), nrow = 2, byrow = TRUE)
digitTable = xtra_table(data.frame(a = c(1.234, 1.234), b = c(9.876, 9.876))) |>
  format_digits(matrixDigits)

stopifnot(identical(digitTable$format$digits, matrixDigits))
latexDigits = render_latex(digitTable)
htmlDigits = render_html(digitTable)
stopifnot(
  grepl("1 & 9.9", latexDigits, fixed = TRUE),
  grepl("1.23 & 9.876", latexDigits, fixed = TRUE),
  grepl(">1</td>", htmlDigits, fixed = TRUE),
  grepl(">9.876</td>", htmlDigits, fixed = TRUE)
)

comparisonData = data.frame(
  label = c("greater > value", "less < value"),
  row.names = c("row > one", "row < two"),
  check.names = FALSE
)
colnames(comparisonData) = "comparison > <"
comparisonOutput = render_latex(xtra_table(comparisonData))
stopifnot(
  grepl("comparison $>$ $<$", comparisonOutput, fixed = TRUE),
  grepl("row $>$ one", comparisonOutput, fixed = TRUE),
  grepl("row $<$ two", comparisonOutput, fixed = TRUE),
  grepl("greater $>$ value", comparisonOutput, fixed = TRUE),
  grepl("less $<$ value", comparisonOutput, fixed = TRUE),
  !grepl("comparison > <", comparisonOutput, fixed = TRUE)
)

captureError = function(expr) {
  tryCatch({ force(expr); NULL }, error = function(e) conditionMessage(e))
}
stopifnot(
  identical(captureError(set_latex_sanitizers(base, text = "identity")), "sanitizers must be functions."),
  grepl(
    "matching the data",
    captureError(format_digits(base, matrix(1, 3, 2))),
    fixed = TRUE
  )
)

stopifnot(
  grepl(
    "supported style",
    captureError(set_latex_math_style_exponents(exponents, "dollar")),
    fixed = TRUE
  ),
  identical(
    set_latex_math_style_exponents(exponents, TRUE)$renderers$latex$mathStyleExponents,
    "inline"
  ),
  identical(
    set_latex_math_style_exponents(exponents, FALSE)$renderers$latex$mathStyleExponents,
    "off"
  )
)
