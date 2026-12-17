### Characterisation tests for LaTeX table-envelope rendering
###
### These tests capture current output for representative envelope options that
### surround the table body. They protect behaviour before any later extraction
### or reorganisation of the remaining LaTeX renderer setup.

library(xtable)

assertSameOutput <- function(actual, expected, label) {
  if (!identical(actual, expected)) {
    cat("\nUnexpected output for ", label, "\n", sep = "")
    cat("--- actual ---\n")
    cat(actual, sep = "")
    cat("\n--- expected ---\n")
    cat(expected, sep = "")
    cat("\n")
    stop("LaTeX envelope characterisation output changed: ", label,
         call. = FALSE)
  }
}

assertIdentical <- function(actual, expected, label) {
  if (!identical(actual, expected)) {
    stop(label, " changed", call. = FALSE)
  }
}

captureWarning <- function(expr) {
  warningMessage <- NULL
  value <- withCallingHandlers(
    expr,
    warning = function(w) {
      warningMessage <<- conditionMessage(w)
      invokeRestart("muffleWarning")
    }
  )
  list(value = value, warning = warningMessage)
}

x <- xtable(
  data.frame(A = 1.2, row.names = "r1"),
  caption = "Envelope caption",
  label = "tab:envelope"
)

nonFloating <- print(
  x,
  type = "latex",
  floating = FALSE,
  comment = FALSE,
  print.results = FALSE
)

expectedNonFloating <- paste0(
  "\\begin{tabular}{rr}\n",
  "  \\hline\n",
  " & A \\\\ \n",
  "  \\hline\n",
  "r1 & 1.20 \\\\ \n",
  "   \\hline\n",
  "\\end{tabular}\n"
)

assertSameOutput(nonFloating, expectedNonFloating,
                 "non-floating tabular")

longtableTopTable <- xtable(
  data.frame(A = 1.2, row.names = "r1"),
  caption = c("Long caption", "Short caption"),
  label = "tab:longtop"
)

longtableTop <- print(
  longtableTopTable,
  type = "latex",
  floating = FALSE,
  tabular.environment = "longtable",
  caption.placement = "top",
  comment = FALSE,
  print.results = FALSE
)

expectedLongtableTop <- paste0(
  "\\begin{longtable}{rr}\n",
  "\\caption[Short caption]{Long caption} \\\\ \n",
  "  \\hline\n",
  " & A \\\\ \n",
  "  \\hline\n",
  "r1 & 1.20 \\\\ \n",
  "   \\hline\n",
  "\\hline\n",
  "\\label{tab:longtop}\n",
  "\\end{longtable}\n"
)

assertSameOutput(longtableTop, expectedLongtableTop,
                 "longtable with top caption")

longtableBottom <- print(
  x,
  type = "latex",
  floating = FALSE,
  tabular.environment = "longtable",
  caption.placement = "bottom",
  comment = FALSE,
  print.results = FALSE
)

expectedLongtableBottom <- paste0(
  "\\begin{longtable}{rr}\n",
  "  \\hline\n",
  " & A \\\\ \n",
  "  \\hline\n",
  "r1 & 1.20 \\\\ \n",
  "   \\hline\n",
  "\\hline\n",
  "\\caption{Envelope caption} \n",
  "\\label{tab:envelope}\n",
  "\\end{longtable}\n"
)

assertSameOutput(longtableBottom, expectedLongtableBottom,
                 "longtable with bottom caption")

tabularx <- print(
  x,
  type = "latex",
  floating = FALSE,
  tabular.environment = "tabularx",
  width = "\\textwidth",
  comment = FALSE,
  print.results = FALSE
)

expectedTabularx <- paste0(
  "\\begin{tabularx}{\\textwidth}{rr}\n",
  "  \\hline\n",
  " & A \\\\ \n",
  "  \\hline\n",
  "r1 & 1.20 \\\\ \n",
  "   \\hline\n",
  "\\end{tabularx}\n"
)

assertSameOutput(tabularx, expectedTabularx,
                 "tabularx width")

scaled <- print(
  x,
  type = "latex",
  floating = FALSE,
  scalebox = 0.8,
  comment = FALSE,
  print.results = FALSE
)

expectedScaled <- paste0(
  "\\scalebox{0.8}{\n",
  "\\begin{tabular}{rr}\n",
  "  \\hline\n",
  " & A \\\\ \n",
  "  \\hline\n",
  "r1 & 1.20 \\\\ \n",
  "   \\hline\n",
  "\\end{tabular}\n",
  "}\n"
)

assertSameOutput(scaled, expectedScaled,
                 "scaled non-floating table")

nested <- print(
  x,
  type = "latex",
  latex.environments = c("center", "small", "flushleft"),
  comment = FALSE,
  print.results = FALSE
)

expectedNested <- paste0(
  "\\begin{table}[ht]\n",
  "\\centering\n",
  "\\begin{small}\n",
  "\\begin{flushleft}\n",
  "\\begin{tabular}{rr}\n",
  "  \\hline\n",
  " & A \\\\ \n",
  "  \\hline\n",
  "r1 & 1.20 \\\\ \n",
  "   \\hline\n",
  "\\end{tabular}\n",
  "\\caption{Envelope caption} \n",
  "\\label{tab:envelope}\n",
  "\\end{flushleft}\n",
  "\\end{small}\n",
  "\\end{table}\n"
)

assertSameOutput(nested, expectedNested,
                 "nested LaTeX environments")

ignoredWidth <- captureWarning(
  print(
    x,
    type = "latex",
    floating = FALSE,
    width = "\\textwidth",
    comment = FALSE,
    print.results = FALSE
  )
)

assertIdentical(
  ignoredWidth$warning,
  paste0(
    "Ignoring 'width' argument.  The 'tabular' and 'longtable' ",
    "environments do not support a width specification.  Use another ",
    "environment such as 'tabular*' or 'tabularx' to specify the width."
  ),
  "unsupported width warning"
)

assertSameOutput(ignoredWidth$value, expectedNonFloating,
                 "ignored tabular width output")

sized <- print(
  x,
  type = "latex",
  floating = FALSE,
  size = "small",
  comment = FALSE,
  print.results = FALSE
)

expectedSized <- paste0(
  "\\begingroup\\small\n",
  "\\begin{tabular}{rr}\n",
  "  \\hline\n",
  " & A \\\\ \n",
  "  \\hline\n",
  "r1 & 1.20 \\\\ \n",
  "   \\hline\n",
  "\\end{tabular}\n",
  "\\endgroup\n"
)

assertSameOutput(sized, expectedSized,
                 "non-floating table with size wrapper")

captionWidth <- print(
  x,
  type = "latex",
  caption.width = "0.8\\textwidth",
  comment = FALSE,
  print.results = FALSE
)

expectedCaptionWidth <- paste0(
  "\\begin{table}[ht]\n",
  "\\centering\n",
  "\\begin{tabular}{rr}\n",
  "  \\hline\n",
  " & A \\\\ \n",
  "  \\hline\n",
  "r1 & 1.20 \\\\ \n",
  "   \\hline\n",
  "\\end{tabular}\n",
  "\\parbox{0.8\\textwidth}{\\caption{Envelope caption}} \n",
  "\\label{tab:envelope}\n",
  "\\end{table}\n"
)

assertSameOutput(captionWidth, expectedCaptionWidth,
                 "caption width wrapper")
