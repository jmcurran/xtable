library(xtable)

data = data.frame(A = 1:2, B = 3:4, row.names = c("first", "second"))
structured = xtra_table(data) |>
  set_horizontal_rules(c(-1, 0, 1, 2), "booktabs") |>
  set_name_rotation(rowNames = TRUE, columnNames = TRUE) |>
  add_heading_row(c("", "Measurements"), c(1, 2), "before")

latex = render_latex(structured)
stopifnot(
  grepl("\\toprule", latex, fixed = TRUE),
  grepl("\\midrule", latex, fixed = TRUE),
  grepl("\\bottomrule", latex, fixed = TRUE),
  grepl("\\multicolumn{2}{c}{Measurements}", latex, fixed = TRUE),
  grepl("\\begin{sideways}A\\end{sideways}", latex, fixed = TRUE),
  grepl("\\begin{sideways}first\\end{sideways}", latex, fixed = TRUE)
)

html = render_html(structured)
stopifnot(
  grepl("class=\"xtra-heading-row\"", html, fixed = TRUE),
  grepl("scope=\"colgroup\" colspan=\"2\" style=\"text-align: center;\">Measurements", html, fixed = TRUE),
  grepl("class=\"xtra-rotated\"", html, fixed = TRUE),
  grepl("class=\"xtra-rule-after\"", html, fixed = TRUE)
)

noRules = xtra_table(data) |>
  set_horizontal_rules(integer()) |>
  render_latex()
stopifnot(!grepl("\\hline", noRules, fixed = TRUE))

noColumnNames = xtra_table(data) |>
  omit_col_names() |>
  render_latex()
stopifnot(
  identical(lengths(regmatches(noColumnNames, gregexpr("\\hline", noColumnNames, fixed = TRUE))), 2L)
)

captureError = function(expr) {
  tryCatch({ force(expr); NULL }, error = function(e) conditionMessage(e))
}
stopifnot(
  identical(
    captureError(set_horizontal_rules(xtra_table(data), 3)),
    "positions must be between -1 and the number of data rows."
  ),
  identical(
    captureError(add_heading_row(xtra_table(data), "Group", 2)),
    "spans must cover every displayed column."
  )
)
