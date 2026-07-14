#!/usr/bin/env Rscript

sourceFile = file.path("R", "xtra-table.R")
namespaceFile = "NAMESPACE"
vignetteFile = file.path("vignettes", "xtraTableGallery.Rnw")
testFile = file.path("tests", "test.xtra_table.auto-print.R")
manualFile = file.path("man", "print.xtra_table.Rd")
reviewFile = file.path("review", "stage18.5-auto-print-and-mathematical-headings.md")

requiredFiles = c(sourceFile, namespaceFile, vignetteFile, testFile, manualFile, reviewFile)
stopifnot(all(file.exists(requiredFiles)))

sourceText = paste(readLines(sourceFile, warn = FALSE), collapse = "\n")
namespaceText = paste(readLines(namespaceFile, warn = FALSE), collapse = "\n")
vignetteText = paste(readLines(vignetteFile, warn = FALSE), collapse = "\n")

stopifnot(
  grepl("print.xtra_table = function", sourceText, fixed = TRUE),
  grepl('getOption("xtra_table.output", "latex")', sourceText, fixed = TRUE),
  grepl('S3method("print", "xtra_table")', namespaceText, fixed = TRUE),
  grepl('xtra_table.output = "latex"', vignetteText, fixed = TRUE),
  !grepl("render_latex() |>\n  print()", vignetteText, fixed = TRUE),
  grepl('attr(table, "mathematicalColumnNames")', sourceText, fixed = TRUE)
)

cat("xtra_table auto-print and mathematical-heading checks passed.\n")
