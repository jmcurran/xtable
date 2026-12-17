### State, validation, and exact-output tests for the row-name column label

library(xtable)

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

sourceData = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, 0.75),
  row.names = c("alpha", "beta"),
  check.names = FALSE
)

original = xtra_table(sourceData)
labelled = set_row_name_label(original, "Parameter & term")
mathematical = set_row_name_label(original, "$\\theta$")
rowEnd = " \\\\"

expectedLatex = paste(
  c(
    "\\begin{table}",
    "\\centering",
    "\\begin{tabular}{llr}",
    "  \\hline",
    paste0("  Parameter \\& term & term & estimate", rowEnd),
    "  \\hline",
    paste0("  alpha & Intercept & 1.25", rowEnd),
    paste0("  beta & Slope & 0.75", rowEnd),
    "  \\hline",
    "\\end{tabular}",
    "\\end{table}"
  ),
  collapse = "\n"
)
expectedHtml = paste(
  c(
    "<table>",
    "  <thead>",
    "    <tr>",
    "      <th scope=\"col\" style=\"text-align: left;\">Parameter &amp; term</th>",
    "      <th scope=\"col\" style=\"text-align: left;\">term</th>",
    "      <th scope=\"col\" style=\"text-align: right;\">estimate</th>",
    "    </tr>",
    "  </thead>",
    "  <tbody>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">alpha</th>",
    "      <td style=\"text-align: left;\">Intercept</td>",
    "      <td style=\"text-align: right;\">1.25</td>",
    "    </tr>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">beta</th>",
    "      <td style=\"text-align: left;\">Slope</td>",
    "      <td style=\"text-align: right;\">0.75</td>",
    "    </tr>",
    "  </tbody>",
    "</table>"
  ),
  collapse = "\n"
)

stopifnot(
  is.null(original$table$rowNameLabel),
  identical(labelled$table$rowNameLabel, "Parameter & term"),
  identical(rownames(labelled$data), rownames(sourceData)),
  identical(labelled$data, sourceData),
  identical(unclass(render_latex(original)), unclass(render_latex(xtra_table(sourceData)))),
  identical(unclass(render_latex(labelled)), expectedLatex),
  identical(unclass(render_html(labelled)), expectedHtml),
  identical(set_row_name_label(labelled, NULL), original)
)

stopifnot(
  grepl("$\\theta$ & term", unclass(render_latex(mathematical)), fixed = TRUE),
  grepl(">$\\theta$</th>", unclass(render_html(mathematical)), fixed = TRUE)
)

rowsHidden = labelled |> omit_row_names()
columnsHidden = labelled |> omit_column_names()
stopifnot(
  identical(rowsHidden$table$rowNameLabel, labelled$table$rowNameLabel),
  identical(columnsHidden$table$rowNameLabel, labelled$table$rowNameLabel),
  !grepl("Parameter", unclass(render_latex(rowsHidden)), fixed = TRUE),
  !grepl("Parameter", unclass(render_html(rowsHidden)), fixed = TRUE),
  !grepl("Parameter", unclass(render_latex(columnsHidden)), fixed = TRUE),
  !grepl("Parameter", unclass(render_html(columnsHidden)), fixed = TRUE)
)

rotated = labelled |> set_name_rotation(columnNames = TRUE)
stopifnot(
  grepl("Parameter \\& term", unclass(render_latex(rotated)), fixed = TRUE),
  !grepl("\\begin{sideways}Parameter", unclass(render_latex(rotated)), fixed = TRUE),
  grepl("class=\"xtra-rotated\" style=\"text-align: left;\">Parameter &amp; term</th>",
    unclass(render_html(rotated)), fixed = TRUE)
)

withHeading = labelled |>
  add_heading_row("Regression results", spans = 3L, position = "before")
stopifnot(
  grepl("\\multicolumn{3}{c}{Regression results}",
    unclass(render_latex(withHeading)), fixed = TRUE),
  grepl("Parameter \\& term & term & estimate",
    unclass(render_latex(withHeading)), fixed = TRUE),
  grepl("colspan=\"3\" style=\"text-align: center;\">Regression results</th>",
    unclass(render_html(withHeading)), fixed = TRUE),
  grepl(">Parameter &amp; term</th>", unclass(render_html(withHeading)), fixed = TRUE)
)

sameObject = labelled
htmlFirst = render_html(sameObject)
latexSecond = render_latex(sameObject)
stopifnot(
  identical(sameObject, labelled),
  grepl("Parameter &amp; term", unclass(htmlFirst), fixed = TRUE),
  grepl("Parameter \\& term", unclass(latexSecond), fixed = TRUE)
)

stopifnot(
  identical(
    captureError(set_row_name_label(data.frame(x = 1), "Rows")),
    "x must be an xtra_table object."
  ),
  identical(
    captureError(set_row_name_label(original, NA_character_)),
    "label must be NULL or one non-missing character value."
  ),
  identical(
    captureError(set_row_name_label(original, character())),
    "label must be NULL or one non-missing character value."
  ),
  identical(
    captureError(set_row_name_label(original, c("Rows", "Terms"))),
    "label must be NULL or one non-missing character value."
  )
)
