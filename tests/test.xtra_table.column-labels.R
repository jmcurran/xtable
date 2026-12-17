### State, validation, and exact-output tests for xtra_table column labels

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
  `estimate value` = c(1.25, 0.75),
  row.names = c("alpha", "beta"),
  check.names = FALSE
)

original = xtra_table(sourceData)
complete = set_column_labels(original, c("Model term", "Estimated value"))
partial = set_column_labels(original, c(`estimate value` = "Estimate & value"))
mathematical = set_column_labels(original, c(
  term = "\\(\\theta\\)",
  `estimate value` = "$\\hat{\\beta}$"
))

rowEnd = " \\\\"
expectedLatex = paste(
  c(
    "\\begin{table}",
    "\\centering",
    "\\begin{tabular}{llr}",
    "  \\hline",
    paste0("   & Model term & Estimated value", rowEnd),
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
    "      <th scope=\"col\" style=\"text-align: left;\"></th>",
    "      <th scope=\"col\" style=\"text-align: left;\">Model term</th>",
    "      <th scope=\"col\" style=\"text-align: right;\">Estimated value</th>",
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
  is.null(original$table$columnLabels),
  identical(complete$table$columnLabels, c("Model term", "Estimated value")),
  identical(partial$table$columnLabels, c("term", "Estimate & value")),
  identical(names(complete$data), names(sourceData)),
  identical(complete$data, sourceData),
  identical(original$data, sourceData),
  identical(unclass(render_latex(complete)), expectedLatex),
  identical(unclass(render_html(complete)), expectedHtml),
  identical(set_column_labels(complete, NULL), original)
)

partialLatex = unclass(render_latex(partial))
partialHtml = unclass(render_html(partial))
stopifnot(
  grepl("term & Estimate \\& value", partialLatex, fixed = TRUE),
  grepl("term</th>", partialHtml, fixed = TRUE),
  grepl("Estimate &amp; value</th>", partialHtml, fixed = TRUE)
)

mathematicalLatex = unclass(render_latex(mathematical))
mathematicalHtml = unclass(render_html(mathematical))
stopifnot(
  grepl("\\(\\theta\\) & $\\hat{\\beta}$", mathematicalLatex, fixed = TRUE),
  grepl(">\\(\\theta\\)</th>", mathematicalHtml, fixed = TRUE),
  grepl(">$\\hat{\\beta}$</th>", mathematicalHtml, fixed = TRUE)
)

hidden = complete |>
  omit_column_names()
rotated = complete |>
  set_name_rotation(columnNames = TRUE)
stopifnot(
  identical(hidden$table$columnLabels, complete$table$columnLabels),
  !grepl("Model term", unclass(render_latex(hidden)), fixed = TRUE),
  !grepl("Model term", unclass(render_html(hidden)), fixed = TRUE),
  grepl("\\begin{sideways}Model term\\end{sideways}",
    unclass(render_latex(rotated)), fixed = TRUE),
  grepl("class=\"xtra-rotated\" style=\"text-align: left;\">Model term</th>",
    unclass(render_html(rotated)), fixed = TRUE)
)

withHeading = complete |>
  add_heading_row("Regression results", spans = 3L, position = "before")
stopifnot(
  grepl("\\multicolumn{3}{c}{Regression results}",
    unclass(render_latex(withHeading)), fixed = TRUE),
  grepl("Model term & Estimated value", unclass(render_latex(withHeading)), fixed = TRUE),
  grepl("colspan=\"3\" style=\"text-align: center;\">Regression results</th>",
    unclass(render_html(withHeading)), fixed = TRUE),
  grepl(">Model term</th>", unclass(render_html(withHeading)), fixed = TRUE)
)

fit = lm(mpg ~ wt, data = mtcars)
statistical = xtra_table(summary(fit))
probabilityName = "Pr(>|t|)"
statisticalPartial = set_column_labels(statistical, c(Estimate = "Coefficient"))
statisticalProbability = set_column_labels(
  statistical,
  setNames("Probability", probabilityName)
)
stopifnot(
  identical(names(statisticalPartial$data), names(statistical$data)),
  grepl("$\\Pr(>|t|)$", unclass(render_latex(statisticalPartial)), fixed = TRUE),
  grepl("Coefficient", unclass(render_latex(statisticalPartial)), fixed = TRUE),
  !grepl("$\\Pr(>|t|)$", unclass(render_latex(statisticalProbability)), fixed = TRUE),
  grepl("Probability", unclass(render_latex(statisticalProbability)), fixed = TRUE),
  grepl("Probability", unclass(render_html(statisticalProbability)), fixed = TRUE)
)

sameObject = complete
latexFirst = render_latex(sameObject)
htmlSecond = render_html(sameObject)
stopifnot(
  identical(sameObject, complete),
  grepl("Model term", unclass(latexFirst), fixed = TRUE),
  grepl("Model term", unclass(htmlSecond), fixed = TRUE)
)

stopifnot(
  identical(
    captureError(set_column_labels(data.frame(x = 1), "X")),
    "x must be an xtra_table object."
  ),
  identical(
    captureError(set_column_labels(original, NA_character_)),
    "labels must be NULL or a non-missing character vector."
  ),
  identical(
    captureError(set_column_labels(original, "Only one")),
    "unnamed labels must contain one value per data column."
  ),
  identical(
    captureError(set_column_labels(original, c(term = "Term", "Estimate"))),
    "named labels must have non-empty source-column names."
  ),
  identical(
    captureError(set_column_labels(original, c(term = "Term", term = "Again"))),
    "named labels must have unique non-empty source-column names."
  ),
  identical(
    captureError(set_column_labels(original, c(missing = "Missing"))),
    "unknown source column name: missing."
  )
)

duplicateSource = xtra_table(
  data.frame(1:2, 3:4, check.names = FALSE)
)
names(duplicateSource$data) = c("value", "value")
stopifnot(
  identical(
    captureError(set_column_labels(duplicateSource, c(value = "Value"))),
    "named labels require unique source column names."
  )
)
