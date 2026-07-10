### Exact-output tests for the initial xtra_table LaTeX renderer

library(xtable)

sourceData = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, NA_real_),
  check.names = FALSE
)

configured = xtra_table(sourceData) |>
  set_caption("Regression & results") |>
  set_label("tab:regression_results") |>
  set_alignment(c("left", "right")) |>
  format_digits(c(0, 3)) |>
  set_display(c("string", "fixed")) |>
  set_missing_value("NA")

rowEnd = " \\\\"

expected = paste(
  c(
    "\\begin{table}",
    "\\centering",
    "\\begin{tabular}{llr}",
    "  \\hline",
    paste0("   & term & estimate", rowEnd),
    "  \\hline",
    paste0("  1 & Intercept & 1.250", rowEnd),
    paste0("  2 & Slope & NA", rowEnd),
    "  \\hline",
    "\\end{tabular}",
    "\\caption{Regression \\& results}",
    "\\label{tab:regression\\_results}",
    "\\end{table}"
  ),
  collapse = "\n"
)

rendered = render_latex(configured)
stopifnot(identical(rendered, expected))

defaultData = data.frame(
  name = c("A_B", "C&D"),
  count = c(2L, 3L),
  value = c(1.2, 4.5)
)

defaultExpected = paste(
  c(
    "\\begin{table}",
    "\\centering",
    "\\begin{tabular}{llrr}",
    "  \\hline",
    paste0("   & name & count & value", rowEnd),
    "  \\hline",
    paste0("  1 & A\\_B & 2 & 1.20", rowEnd),
    paste0("  2 & C\\&D & 3 & 4.50", rowEnd),
    "  \\hline",
    "\\end{tabular}",
    "\\end{table}"
  ),
  collapse = "\n"
)

stopifnot(identical(render_latex(xtra_table(defaultData)), defaultExpected))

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

unsupported = xtra_table(sourceData)
unsupported$renderers$latex$booktabs = TRUE

stopifnot(
  identical(
    captureError(render_latex(unsupported)),
    "Renderer-specific LaTeX settings are not supported yet."
  ),
  identical(
    captureError(render_latex(data.frame(x = 1))),
    "x must be an xtra_table object."
  )
)
