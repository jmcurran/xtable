### Characterisation tests for HTML renderer preparation
###
### These tests intentionally capture current output for HTML-specific wrapper,
### caption, alignment, and empty-table behaviour. They should fail if later
### refactoring changes the rendered HTML text.

library(xtable)

assertSameOutput <- function(actual, expected, label) {
  if (!identical(actual, expected)) {
    cat("\nUnexpected output for ", label, "\n", sep = "")
    cat("--- actual ---\n")
    cat(actual, sep = "")
    cat("\n--- expected ---\n")
    cat(expected, sep = "")
    cat("\n")
    stop(
      "print.xtable HTML characterisation output changed: ",
      label,
      call. = FALSE
    )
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

customAttributesTopCaption <- print(
  basicTable,
  type = "html",
  html.table.attributes = 'class="xtable" data-role="results"',
  caption.placement = "top",
  comment = FALSE,
  print.results = FALSE
)

expectedCustomAttributesTopCaption <- paste0(
  '<table class="xtable" data-role="results">\n',
  '<caption align="top"> Example caption </caption>\n',
  '<tr> <th>  </th> <th> A </th> <th> B </th>  </tr>\n',
  '  <tr> <td align="right"> r1 </td> <td align="right"> 1.20 </td> <td align="right"> 5.60 </td> </tr>\n',
  '  <tr> <td align="right"> r2 </td> <td align="right"> 3.40 </td> <td align="right"> 7.80 </td> </tr>\n',
  '   </table>\n'
)

assertSameOutput(
  customAttributesTopCaption,
  expectedCustomAttributesTopCaption,
  "custom HTML attributes with top caption"
)

mixed <- data.frame(
  Left = c("alpha", "beta"),
  Centre = c("x", "y"),
  Right = c(1.2, 3.4),
  Paragraph = c("long", "text")
)

mixedTable <- xtable(mixed)
align(mixedTable) <- c("l", "l", "c", "r", "p{3cm}")

mixedAlignmentNoRowNames <- print(
  mixedTable,
  type = "html",
  include.rownames = FALSE,
  comment = FALSE,
  print.results = FALSE
)

expectedMixedAlignmentNoRowNames <- paste0(
  '<table border=1>\n',
  '<tr> <th> Left </th> <th> Centre </th> <th> Right </th> <th> Paragraph </th>  </tr>\n',
  '  <tr> <td> alpha </td> <td align="center"> x </td> <td align="right"> 1.20 </td> <td> long </td> </tr>\n',
  '  <tr> <td> beta </td> <td align="center"> y </td> <td align="right"> 3.40 </td> <td> text </td> </tr>\n',
  '   </table>\n'
)

assertSameOutput(
  mixedAlignmentNoRowNames,
  expectedMixedAlignmentNoRowNames,
  "mixed HTML alignment without row names"
)

empty <- data.frame(
  A = numeric(0),
  B = character(0)
)

emptyTable <- xtable(
  empty,
  caption = "Empty table",
  label = "tab:empty"
)

zeroRowTable <- print(
  emptyTable,
  type = "html",
  comment = FALSE,
  print.results = FALSE
)

expectedZeroRowTable <- paste0(
  '<table border=1>\n',
  '<caption align="bottom"> Empty table </caption>\n',
  '<tr> <th>  </th> <th> A </th> <th> B </th>  </tr>\n',
  '  <a name=tab:empty></a>\n',
  '</table>\n'
)

assertSameOutput(
  zeroRowTable,
  expectedZeroRowTable,
  "zero-row HTML table"
)

htmlOnlyContents <- print(
  basicTable,
  type = "html",
  only.contents = TRUE,
  comment = FALSE,
  print.results = FALSE
)

expectedHtmlOnlyContents <- paste0(
  '<tr> <th>  </th> <th> A </th> <th> B </th>  </tr>\n',
  '  <tr> <td align="right"> r1 </td> <td align="right"> 1.20 </td> <td align="right"> 5.60 </td> </tr>\n',
  '  <tr> <td align="right"> r2 </td> <td align="right"> 3.40 </td> <td align="right"> 7.80 </td> </tr>\n',
  '   '
)

assertSameOutput(
  htmlOnlyContents,
  expectedHtmlOnlyContents,
  "HTML only.contents"
)
