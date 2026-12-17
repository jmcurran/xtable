### State and exact-output tests for xtra_table name inclusion

library(xtable)

sourceData = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, 0.75),
  row.names = c("alpha", "beta"),
  check.names = FALSE
)

rowEnd = " \\\\"

expectedLatex = list(
  both = paste(
    c(
      "\\begin{table}",
      "\\centering",
      "\\begin{tabular}{llr}",
      "  \\hline",
      paste0("   & term & estimate", rowEnd),
      "  \\hline",
      paste0("  alpha & Intercept & 1.25", rowEnd),
      paste0("  beta & Slope & 0.75", rowEnd),
      "  \\hline",
      "\\end{tabular}",
      "\\end{table}"
    ),
    collapse = "\n"
  ),
  rowsOff = paste(
    c(
      "\\begin{table}",
      "\\centering",
      "\\begin{tabular}{lr}",
      "  \\hline",
      paste0("  term & estimate", rowEnd),
      "  \\hline",
      paste0("  Intercept & 1.25", rowEnd),
      paste0("  Slope & 0.75", rowEnd),
      "  \\hline",
      "\\end{tabular}",
      "\\end{table}"
    ),
    collapse = "\n"
  ),
  columnsOff = paste(
    c(
      "\\begin{table}",
      "\\centering",
      "\\begin{tabular}{llr}",
      "  \\hline",
      paste0("  alpha & Intercept & 1.25", rowEnd),
      paste0("  beta & Slope & 0.75", rowEnd),
      "  \\hline",
      "\\end{tabular}",
      "\\end{table}"
    ),
    collapse = "\n"
  ),
  neither = paste(
    c(
      "\\begin{table}",
      "\\centering",
      "\\begin{tabular}{lr}",
      "  \\hline",
      paste0("  Intercept & 1.25", rowEnd),
      paste0("  Slope & 0.75", rowEnd),
      "  \\hline",
      "\\end{tabular}",
      "\\end{table}"
    ),
    collapse = "\n"
  )
)

expectedHtml = list(
  both = paste(
    c(
      "<table>",
      "  <thead>",
      "    <tr>",
      "      <th scope=\"col\" style=\"text-align: left;\"></th>",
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
  ),
  rowsOff = paste(
    c(
      "<table>",
      "  <thead>",
      "    <tr>",
      "      <th scope=\"col\" style=\"text-align: left;\">term</th>",
      "      <th scope=\"col\" style=\"text-align: right;\">estimate</th>",
      "    </tr>",
      "  </thead>",
      "  <tbody>",
      "    <tr>",
      "      <td style=\"text-align: left;\">Intercept</td>",
      "      <td style=\"text-align: right;\">1.25</td>",
      "    </tr>",
      "    <tr>",
      "      <td style=\"text-align: left;\">Slope</td>",
      "      <td style=\"text-align: right;\">0.75</td>",
      "    </tr>",
      "  </tbody>",
      "</table>"
    ),
    collapse = "\n"
  ),
  columnsOff = paste(
    c(
      "<table>",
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
  ),
  neither = paste(
    c(
      "<table>",
      "  <tbody>",
      "    <tr>",
      "      <td style=\"text-align: left;\">Intercept</td>",
      "      <td style=\"text-align: right;\">1.25</td>",
      "    </tr>",
      "    <tr>",
      "      <td style=\"text-align: left;\">Slope</td>",
      "      <td style=\"text-align: right;\">0.75</td>",
      "    </tr>",
      "  </tbody>",
      "</table>"
    ),
    collapse = "\n"
  )
)

original = xtra_table(sourceData)
both = original
rowsOff = include_row_names(original, FALSE)
columnsOff = include_col_names(original, FALSE)
neither = original |>
  omit_row_names() |>
  omit_col_names()

objects = list(
  both = both,
  rowsOff = rowsOff,
  columnsOff = columnsOff,
  neither = neither
)

expectedState = list(
  both = c(TRUE, TRUE),
  rowsOff = c(FALSE, TRUE),
  columnsOff = c(TRUE, FALSE),
  neither = c(FALSE, FALSE)
)

for (name in names(objects)) {
  object = objects[[name]]
  state = c(
    object$table$includeRowNames,
    object$table$includeColumnNames
  )

  stopifnot(
    identical(state, expectedState[[name]]),
    identical(unclass(render_latex(object)), expectedLatex[[name]]),
    identical(unclass(render_html(object)), expectedHtml[[name]])
  )
}

stopifnot(
  identical(original$table$includeRowNames, TRUE),
  identical(original$table$includeColumnNames, TRUE),
  identical(include_row_names(rowsOff)$table$includeRowNames, TRUE),
  identical(include_column_names(columnsOff)$table$includeColumnNames, TRUE),
  identical(include_col_names(columnsOff)$table$includeColumnNames, TRUE),
  identical(omit_row_names(original), include_row_names(original, FALSE)),
  identical(omit_column_names(original), include_column_names(original, FALSE)),
  identical(omit_col_names(original), include_col_names(original, FALSE)),
  identical(include_row_names(original, TRUE), original),
  identical(include_column_names(original, TRUE), original),
  identical(original$data, sourceData),
  identical(original$table$includeRowNames, TRUE),
  identical(original$table$includeColumnNames, TRUE)
)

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

stopifnot(
  identical(
    captureError(include_row_names(data.frame(x = 1))),
    "x must be an xtra_table object."
  ),
  identical(
    captureError(include_column_names(original, NA)),
    "include must be a single non-missing logical value."
  ),
  identical(
    captureError(include_row_names(original, c(TRUE, FALSE))),
    "include must be a single non-missing logical value."
  )
)
