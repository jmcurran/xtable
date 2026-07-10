### Characterisation tests for specialised xtable print methods
###
### These tests intentionally capture current output and current error
### behaviour for specialised S3 print methods before internal print
### rendering refactors.

library(xtable)

assertSameOutput <- function(actual, expected, label) {
  if (!identical(actual, expected)) {
    cat("\nUnexpected output for ", label, "\n", sep = "")
    cat("--- actual ---\n")
    cat(actual, sep = "")
    cat("\n--- expected ---\n")
    cat(expected, sep = "")
    cat("\n")
    stop("specialised print characterisation output changed: ", label,
         call. = FALSE)
  }
}

assertSameValue <- function(actual, expected, label) {
  if (!identical(actual, expected)) {
    cat("\nUnexpected value for ", label, "\n", sep = "")
    cat("actual:   ", actual, "\n", sep = "")
    cat("expected: ", expected, "\n", sep = "")
    stop("specialised print characterisation value changed: ", label,
         call. = FALSE)
  }
}

### print.xtableMatharray ---------------------------------------------------

mathMatrix <- matrix(c(1.1, 3.3, 2.2, 4.4), nrow = 2)
mathTable <- xtableMatharray(mathMatrix, digits = 1)

mathOutput <- print(
  mathTable,
  print.results = FALSE
)

expectedMathOutput <- paste0(
  "\\begin{array}{rr}\n",
  "  1.1 & 2.2 \\\\ \n",
  "  3.3 & 4.4 \\\\ \n",
  "  \\end{array}\n"
)

assertSameOutput(mathOutput, expectedMathOutput,
                 "print.xtableMatharray default array output")

mathScaledOutput <- print(
  mathTable,
  print.results = FALSE,
  scalebox = 0.5
)

expectedMathScaledOutput <- paste0(
  "\\scalebox{0.5}{\n",
  "\\begin{array}{rr}\n",
  "  1.1 & 2.2 \\\\ \n",
  "  3.3 & 4.4 \\\\ \n",
  "  \\end{array}\n",
  "}\n"
)

assertSameOutput(mathScaledOutput, expectedMathScaledOutput,
                 "print.xtableMatharray scaled array output")

### print.xtableList --------------------------------------------------------

listInput <- list(
  data.frame(value = c(1, 2)),
  data.frame(value = c(3, 4))
)
attr(listInput, "subheadings") <- c("First group", "Second group")
attr(listInput, "message") <- "List message"

listTable <- xtableList(listInput)

listOutput <- print(
  listTable,
  type = "latex",
  only.contents = TRUE,
  comment = FALSE,
  print.results = FALSE
)

expectedListOutput <- paste0(
  " & value \\\\ \n",
  "  \\hline\n",
  "\\multicolumn{2}{l}{First group}\\\\\n",
  "1 & 1.00 \\\\ \n",
  "  2 & 2.00 \\\\ \n",
  "   \\hline\n",
  "\\multicolumn{2}{l}{Second group}\\\\\n",
  "3 & 3.00 \\\\ \n",
  "  4 & 4.00 \\\\ \n",
  "   \\hline\n",
  "\\multicolumn{2}{l}{List message}\\\\\n"
)

assertSameOutput(listOutput, expectedListOutput,
                 "print.xtableList single column grouped output")

listHtmlError <- tryCatch(
  print(listTable, type = "html", print.results = FALSE),
  error = function(e) e
)

assertSameValue(conditionMessage(listHtmlError),
                "print.xtableList not yet implemented for this type",
                "print.xtableList HTML error")

### print.xtableFtable ------------------------------------------------------

ftableInput <- ftable(
  data.frame(
    rowGroup = c("A", "A", "B", "B"),
    colGroup = c("X", "Y", "X", "Y")
  )
)
ftableTable <- xtableFtable(ftableInput)

ftableHtmlError <- tryCatch(
  print(ftableTable, type = "html", print.results = FALSE),
  error = function(e) e
)

assertSameValue(conditionMessage(ftableHtmlError),
                "print.xtableFtable not yet implemented for this type",
                "print.xtableFtable HTML error")

ftableOutput <- print(
  ftableTable,
  type = "latex",
  only.contents = TRUE,
  comment = FALSE,
  print.results = FALSE
)

assertSameValue(grepl("rowGroup", ftableOutput, fixed = TRUE), TRUE,
                "print.xtableFtable row variable label")
assertSameValue(grepl("colGroup", ftableOutput, fixed = TRUE), TRUE,
                "print.xtableFtable column variable label")
assertSameValue(
  grepl("\\\\multicolumn\\{1\\}\\{l\\}\\{[[:space:]]*X\\}",
        ftableOutput),
  TRUE,
  "print.xtableFtable formatted column heading"
)
assertSameValue(
  grepl("(^|\n)[[:space:]]*A[[:space:]]*&", ftableOutput),
  TRUE,
  "print.xtableFtable first row level"
)
assertSameValue(
  grepl("(^|\n)[[:space:]]*B[[:space:]]*&", ftableOutput),
  TRUE,
  "print.xtableFtable second row level"
)
