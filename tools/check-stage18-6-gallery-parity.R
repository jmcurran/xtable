#!/usr/bin/env Rscript

sourceFile = file.path("R", "xtra-table.R")
vignetteFile = file.path("vignettes", "xtraTableGallery.Rnw")
autoPrintTest = file.path("tests", "test.xtra_table.auto-print.R")
ftableTest = file.path("tests", "test.xtra_table.ftable.R")
reviewFile = file.path("review", "stage18.6-gallery-parity-completion.md")

requiredFiles = c(sourceFile, vignetteFile, autoPrintTest, ftableTest, reviewFile)
stopifnot(all(file.exists(requiredFiles)))

sourceText = paste(readLines(sourceFile, warn = FALSE), collapse = "\n")
vignetteText = paste(readLines(vignetteFile, warn = FALSE), collapse = "\n")
autoPrintText = paste(readLines(autoPrintTest, warn = FALSE), collapse = "\n")
ftableText = paste(readLines(ftableTest, warn = FALSE), collapse = "\n")

stopifnot(
  grepl('expression[expression == ">Chi"] = ">\\\\mathrm{Chi}"', sourceText, fixed = TRUE),
  grepl("fit\nclass(fit)\nsummary(fit)", vignetteText, fixed = TRUE),
  grepl("flatCompactLatex = render_latex(flatCompactSource)", vignetteText, fixed = TRUE),
  grepl("flatCompactDisplay = gsub(", vignetteText, fixed = TRUE),
  grepl("cat(flatCompactDisplay, sep = \"\\n\")", vignetteText, fixed = TRUE),
  grepl('labels = c("four", italic("six"), "eight")', vignetteText, fixed = TRUE),
  grepl('$\\\\Pr(>\\\\mathrm{Chi})$', autoPrintText, fixed = TRUE),
  grepl('{\\\\emph{six}}', ftableText, fixed = TRUE)
)

cat("Stage 18.6 gallery parity checks passed.\n")
