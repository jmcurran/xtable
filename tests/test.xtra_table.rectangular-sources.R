### Exact-output and conversion tests for rectangular xtra_table sources

library(xtable)

rowEnd = " \\\\"

matrixSource = matrix(
  1:4,
  nrow = 2,
  dimnames = list(c("r1", "r2"), c("A", "B"))
)
matrixTable = xtra_table(matrixSource)

stopifnot(
  identical(
    matrixTable$data,
    data.frame(A = 1:2, B = 3:4, row.names = c("r1", "r2"))
  ),
  identical(colnames(matrixTable$data), colnames(matrixSource)),
  identical(rownames(matrixTable$data), rownames(matrixSource))
)

matrixLatex = paste(
  c(
    "\\begin{table}",
    "\\centering",
    "\\begin{tabular}{lrr}",
    "  \\hline",
    paste0("   & A & B", rowEnd),
    "  \\hline",
    paste0("  r1 & 1 & 3", rowEnd),
    paste0("  r2 & 2 & 4", rowEnd),
    "  \\hline",
    "\\end{tabular}",
    "\\end{table}"
  ),
  collapse = "\n"
)

matrixHtml = paste(
  c(
    "<table>",
    "  <thead>",
    "    <tr>",
    "      <th scope=\"col\" style=\"text-align: left;\"></th>",
    "      <th scope=\"col\" style=\"text-align: right;\">A</th>",
    "      <th scope=\"col\" style=\"text-align: right;\">B</th>",
    "    </tr>",
    "  </thead>",
    "  <tbody>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">r1</th>",
    "      <td style=\"text-align: right;\">1</td>",
    "      <td style=\"text-align: right;\">3</td>",
    "    </tr>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">r2</th>",
    "      <td style=\"text-align: right;\">2</td>",
    "      <td style=\"text-align: right;\">4</td>",
    "    </tr>",
    "  </tbody>",
    "</table>"
  ),
  collapse = "\n"
)

stopifnot(
  identical(unclass(render_latex(matrixTable)), matrixLatex),
  identical(unclass(render_html(matrixTable)), matrixHtml)
)

oneDimensionalTable = table(
  factor(c("A", "B", "A"), levels = c("A", "B"))
)
names(dimnames(oneDimensionalTable)) = "Grade"
oneDimensional = xtra_table(oneDimensionalTable)

stopifnot(
  identical(names(oneDimensional$data), "Grade"),
  identical(rownames(oneDimensional$data), c("A", "B")),
  identical(as.integer(oneDimensional$data[[1]]), c(2L, 1L))
)

twoDimensionalTable = table(
  Grade3 = factor(c("A", "A", "B"), levels = c("A", "B")),
  Grade6 = factor(c("A", "B", "B"), levels = c("A", "B"))
)
twoDimensional = xtra_table(twoDimensionalTable)

stopifnot(
  identical(names(twoDimensional$data), c("A", "B")),
  identical(rownames(twoDimensional$data), c("A", "B")),
  identical(
    as.integer(as.matrix(twoDimensional$data)),
    as.integer(twoDimensionalTable)
  )
)

tableLatex = paste(
  c(
    "\\begin{table}",
    "\\centering",
    "\\begin{tabular}{lrr}",
    "  \\hline",
    paste0("   & A & B", rowEnd),
    "  \\hline",
    paste0("  A & 1 & 1", rowEnd),
    paste0("  B & 0 & 1", rowEnd),
    "  \\hline",
    "\\end{tabular}",
    "\\end{table}"
  ),
  collapse = "\n"
)

stopifnot(identical(unclass(render_latex(twoDimensional)), tableLatex))

quarterly = ts(1:2, start = c(2020, 2), frequency = 4)
quarterlyTable = xtra_table(quarterly) |>
  format_digits(rep(0L, 4))

stopifnot(
  identical(names(quarterlyTable$data), c("Q1", "Q2", "Q3", "Q4")),
  identical(rownames(quarterlyTable$data), "2020"),
  identical(
    unname(as.numeric(quarterlyTable$data[1, ])),
    c(NA_real_, 1, 2, NA_real_)
  )
)

quarterlyLatex = paste(
  c(
    "\\begin{table}",
    "\\centering",
    "\\begin{tabular}{lrrrr}",
    "  \\hline",
    paste0("   & Q1 & Q2 & Q3 & Q4", rowEnd),
    "  \\hline",
    paste0("  2020 &  & 1 & 2 & ", rowEnd),
    "  \\hline",
    "\\end{tabular}",
    "\\end{table}"
  ),
  collapse = "\n"
)

stopifnot(identical(unclass(render_latex(quarterlyTable)), quarterlyLatex))

multivariateSource = ts(
  matrix(
    1:4,
    nrow = 2,
    dimnames = list(NULL, c("A", "B"))
  ),
  start = c(2020, 1),
  frequency = 4
)
multivariate = xtra_table(multivariateSource) |>
  format_digits(c(0L, 0L))

stopifnot(
  identical(names(multivariate$data), c("A", "B")),
  identical(rownames(multivariate$data), c("2020 Q1", "2020 Q2")),
  identical(
    as.numeric(as.matrix(multivariate$data)),
    as.numeric(as.matrix(multivariateSource))
  )
)

multivariateHtml = paste(
  c(
    "<table>",
    "  <thead>",
    "    <tr>",
    "      <th scope=\"col\" style=\"text-align: left;\"></th>",
    "      <th scope=\"col\" style=\"text-align: right;\">A</th>",
    "      <th scope=\"col\" style=\"text-align: right;\">B</th>",
    "    </tr>",
    "  </thead>",
    "  <tbody>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">2020 Q1</th>",
    "      <td style=\"text-align: right;\">1</td>",
    "      <td style=\"text-align: right;\">3</td>",
    "    </tr>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">2020 Q2</th>",
    "      <td style=\"text-align: right;\">2</td>",
    "      <td style=\"text-align: right;\">4</td>",
    "    </tr>",
    "  </tbody>",
    "</table>"
  ),
  collapse = "\n"
)

stopifnot(identical(unclass(render_html(multivariate)), multivariateHtml))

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

higherDimensionalTable = table(
  factor(c("A", "B")),
  factor(c("C", "D")),
  factor(c("E", "F"))
)

stopifnot(
  identical(
    captureError(xtra_table(higherDimensionalTable)),
    "xtra_table() supports table objects of one or two dimensions only."
  ),
  identical(
    captureError(xtra_table(array(1:8, dim = c(2, 2, 2)))),
    paste(
      "x must be a data frame, matrix, one- or two-dimensional table,",
      "or time-series object."
    )
  )
)
