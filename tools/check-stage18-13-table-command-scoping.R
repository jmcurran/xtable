sourceFile = file.path("R", "xtra-table.R")
testFile = file.path("tests", "test.xtra_table.latex-configuration.R")

stopifnot(file.exists(sourceFile), file.exists(testFile))

sourceText = paste(readLines(sourceFile, warn = FALSE), collapse = "\n")
testText = paste(readLines(testFile, warn = FALSE), collapse = "\n")

stopifnot(
  grepl('lines = c(lines, "\\\\begingroup", config$tableCommands)', sourceText, fixed = TRUE),
  grepl('lines = c(lines, "\\\\endgroup")', sourceText, fixed = TRUE),
  grepl('set_latex_table_commands("\\\\setlength{\\\\tabcolsep}{12pt}")', testText, fixed = TRUE),
  grepl('endGroupIndex < endFloatIndex', testText, fixed = TRUE)
)

cat("Stage 18.13 table-command scoping checks passed.\n")
