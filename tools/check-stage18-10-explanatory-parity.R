#!/usr/bin/env Rscript

vignetteFile = file.path("vignettes", "xtraTableGallery.Rnw")
installedRnwFile = file.path("inst", "doc", "xtraTableGallery.Rnw")
installedRFile = file.path("inst", "doc", "xtraTableGallery.R")
testFile = file.path("tests", "test.xtra_table.gallery-explanations.R")
reviewFile = file.path("review", "stage18.10-explanatory-parity.md")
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
stopifnot(grepl("uncentered = xtra_table(anova(fm3)) |>", vignetteText, fixed = TRUE))
stopifnot(grepl("centered = xtra_table(anova(fm3)) |>", vignetteText, fixed = TRUE))
stopifnot(grepl("A scalar supplies one number of digits", vignetteText, fixed = TRUE))
stopifnot(grepl("A vector supplies one number for each data column", vignetteText, fixed = TRUE))
stopifnot(grepl("A matrix supplies a separate number for every data cell", vignetteText, fixed = TRUE))
stopifnot(grepl("set_latex_longtable_continuation", vignetteText, fixed = TRUE))
stopifnot(grepl("add_heading_row", vignetteText, fixed = TRUE))
stopifnot(grepl("Semantic alignment and raw LaTeX alignment are separate", vignetteText, fixed = TRUE))
stopifnot(grepl("row-name pseudo-column", vignetteText, fixed = TRUE))
stopifnot(grepl("position-zero rule", vignetteText, fixed = TRUE))
stopifnot(!grepl("add.to.row =", vignetteText, fixed = TRUE))
requiredLatexPackages = c("array", "booktabs", "longtable", "rotating", "tabularx")
stopifnot(all(vapply(
  requiredLatexPackages,
  function(packageName) {
    grepl(
      paste0("\\usepackage{", packageName, "}"),
      vignetteText,
      fixed = TRUE
    )
  },
  logical(1)
)))
stopifnot(grepl("glue", descriptionText, fixed = TRUE))

cat("Stage 18.10 explanatory parity checks passed.\n")
