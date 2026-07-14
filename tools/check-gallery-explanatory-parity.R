#!/usr/bin/env Rscript

vignetteFile = file.path("vignettes", "xtraTableGallery.Rnw")
installedRnwFile = file.path("inst", "doc", "xtraTableGallery.Rnw")
installedRFile = file.path("inst", "doc", "xtraTableGallery.R")
testFile = file.path("tests", "test.xtra_table.gallery-explanations.R")
reviewFile = file.path("review", "stage18.11-gallery-explanations-and-verbosity.md")
descriptionFile = "DESCRIPTION"

requiredFiles = c(
  vignetteFile,
  installedRnwFile,
  installedRFile,
  testFile,
  reviewFile,
  descriptionFile
)
stopifnot(all(file.exists(requiredFiles)))

vignetteLines = readLines(vignetteFile, warn = FALSE)
installedLines = readLines(installedRnwFile, warn = FALSE)
vignetteText = paste(vignetteLines, collapse = "\n")
descriptionText = paste(readLines(descriptionFile, warn = FALSE), collapse = "\n")

stopifnot(identical(vignetteLines, installedLines))
stopifnot(grepl("default before it is rendered", vignetteText, fixed = TRUE))
stopifnot(grepl("only the row name is treated as trusted LaTeX", vignetteText, fixed = TRUE))
stopifnot(grepl("vertical rule at the new left edge", vignetteText, fixed = TRUE))
stopifnot(grepl("\\textbackslash{}heavyrulewidth", vignetteText, fixed = TRUE))
stopifnot(grepl("renderer-specific layout commands", vignetteText, fixed = TRUE))
stopifnot(grepl("\\code{\\textbackslash{}usepackage\\{longtable\\}}", vignetteText, fixed = TRUE))
stopifnot(grepl("rotates the complete floating table", vignetteText, fixed = TRUE))
stopifnot(grepl("rescales the complete rendered table", vignetteText, fixed = TRUE))
stopifnot(grepl("Columns of type \\code{X} expand", vignetteText, fixed = TRUE))
stopifnot(grepl("library(glue)", vignetteText, fixed = TRUE))
stopifnot(grepl("computedCaption = glue", vignetteText, fixed = TRUE))
stopifnot(grepl("glue", descriptionText, fixed = TRUE))
stopifnot(grepl("\\FloatBarrier\n\\newpage\n\\subsection{Column alignment}", vignetteText, fixed = TRUE))

requiredLatexPackages = c("array", "booktabs", "longtable", "placeins", "rotating", "tabularx")
stopifnot(all(vapply(
  requiredLatexPackages,
  function(packageName) {
    grepl(paste0("\\usepackage{", packageName, "}"), vignetteText, fixed = TRUE)
  },
  logical(1)
)))

cat("Gallery explanatory parity checks passed.\n")
