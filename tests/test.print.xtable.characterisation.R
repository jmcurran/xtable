### Characterisation tests for core print.xtable rendering
###
### These tests intentionally capture current output for representative
### print.xtable() calls. They should fail if later refactoring changes the
### rendered LaTeX or HTML text.

library(xtable)

assertSameOutput <- function(actual, expected, label) {
  if (!identical(actual, expected)) {
    cat("\nUnexpected output for ", label, "\n", sep = "")
    cat("--- actual ---\n")
    cat(actual, sep = "")
    cat("\n--- expected ---\n")
    cat(expected, sep = "")
    cat("\n")
    stop("print.xtable characterisation output changed: ", label,
         call. = FALSE)
  }
}

basic <- data.frame(
  A = c(1.2, 3.4),
  B = c(5.6, 7.8),
  row.names = c("r1", "r2")
)

basicTable <- xtable(
  basic,
  caption = "Example caption",
  label = "tab:example"
)

latexDefault <- print(
  basicTable,
  type = "latex",
  comment = FALSE,
  print.results = FALSE
)

expectedLatexDefault <- paste0(
  "\\begin{table}[ht]\n",
  "\\centering\n",
  "\\begin{tabular}{rrr}\n",
  "  \\hline\n",
  " & A & B \\\\ \n",
  "  \\hline\n",
  "r1 & 1.20 & 5.60 \\\\ \n",
  "  r2 & 3.40 & 7.80 \\\\ \n",
  "   \\hline\n",
  "\\end{tabular}\n",
  "\\caption{Example caption} \n",
  "\\label{tab:example}\n",
  "\\end{table}\n"
)

assertSameOutput(latexDefault, expectedLatexDefault,
                 "default LaTeX table")

latexNoNames <- print(
  basicTable,
  type = "latex",
  include.rownames = FALSE,
  include.colnames = FALSE,
  comment = FALSE,
  print.results = FALSE
)

expectedLatexNoNames <- paste0(
  "\\begin{table}[ht]\n",
  "\\centering\n",
  "\\begin{tabular}{rr}\n",
  "  \\hline\n",
  "  \\hline\n",
  "1.20 & 5.60 \\\\ \n",
  "  3.40 & 7.80 \\\\ \n",
  "   \\hline\n",
  "\\end{tabular}\n",
  "\\caption{Example caption} \n",
  "\\label{tab:example}\n",
  "\\end{table}\n"
)

assertSameOutput(latexNoNames, expectedLatexNoNames,
                 "LaTeX without row or column names")

latexBooktabs <- print(
  basicTable,
  type = "latex",
  booktabs = TRUE,
  comment = FALSE,
  print.results = FALSE
)

expectedLatexBooktabs <- paste0(
  "\\begin{table}[ht]\n",
  "\\centering\n",
  "\\begin{tabular}{rrr}\n",
  "  \\toprule\n",
  " & A & B \\\\ \n",
  "  \\midrule\n",
  "r1 & 1.20 & 5.60 \\\\ \n",
  "  r2 & 3.40 & 7.80 \\\\ \n",
  "   \\bottomrule\n",
  "\\end{tabular}\n",
  "\\caption{Example caption} \n",
  "\\label{tab:example}\n",
  "\\end{table}\n"
)

assertSameOutput(latexBooktabs, expectedLatexBooktabs,
                 "LaTeX booktabs table")

htmlDefault <- print(
  basicTable,
  type = "html",
  comment = FALSE,
  print.results = FALSE
)

expectedHtmlDefault <- paste0(
  "<table border=1>\n",
  "<caption align=\"bottom\"> Example caption </caption>\n",
  "<tr> <th>  </th> <th> A </th> <th> B </th>  </tr>\n",
  "  <tr> <td align=\"right\"> r1 </td> <td align=\"right\"> 1.20 </td> <td align=\"right\"> 5.60 </td> </tr>\n",
  "  <tr> <td align=\"right\"> r2 </td> <td align=\"right\"> 3.40 </td> <td align=\"right\"> 7.80 </td> </tr>\n",
  "   <a name=tab:example></a>\n",
  "</table>\n"
)

assertSameOutput(htmlDefault, expectedHtmlDefault,
                 "default HTML table")

specialText <- data.frame(
  Label = c("a_b", "x & y"),
  Value = c(-1.25, 2.5),
  row.names = c("row_1", "row_2")
)

identityFunction <- function(x) {
  x
}

onlyContents <- print(
  xtable(specialText),
  type = "latex",
  only.contents = TRUE,
  sanitize.text.function = identityFunction,
  sanitize.rownames.function = identityFunction,
  sanitize.colnames.function = identityFunction,
  comment = FALSE,
  print.results = FALSE
)

expectedOnlyContents <- paste0(
  " & Label & Value \\\\ \n",
  "  \\hline\n",
  "row_1 & a_b & -1.25 \\\\ \n",
  "  row_2 & x & y & 2.50 \\\\ \n",
  "   \\hline\n"
)

assertSameOutput(onlyContents, expectedOnlyContents,
                 "only.contents with identity sanitizers")
