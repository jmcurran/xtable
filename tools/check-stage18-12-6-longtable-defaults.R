#!/usr/bin/env Rscript

vignetteFile = file.path("vignettes", "xtraTableGallery.Rnw")
installedRnwFile = file.path("inst", "doc", "xtraTableGallery.Rnw")
installedRFile = file.path("inst", "doc", "xtraTableGallery.R")
testFile = file.path("tests", "test.xtra_table.gallery-layout.R")
reviewFile = file.path("review", "stage18.12.6-longtable-defaults.md")

requiredFiles = c(
  vignetteFile,
  installedRnwFile,
  installedRFile,
  testFile,
  reviewFile
)
stopifnot(all(file.exists(requiredFiles)))

vignetteLines = readLines(vignetteFile, warn = FALSE)
installedLines = readLines(installedRnwFile, warn = FALSE)
vignetteText = paste(vignetteLines, collapse = "\n")
installedRText = paste(readLines(installedRFile, warn = FALSE), collapse = "\n")

stopifnot(identical(vignetteLines, installedLines))
stopifnot(grepl(
  paste(
    "bigTable = xtra_table(bigMatrix) |>",
    "  set_caption(\"A longtable spanning several pages\") |>",
    "  set_latex_tabular_environment(\"longtable\") |>",
    "  set_horizontal_rules(c(-1, 0))",
    sep = "\n"
  ),
  vignetteText,
  fixed = TRUE
))
stopifnot(!grepl("\\footnotesize", vignetteText, fixed = TRUE))
stopifnot(!grepl("\\setlength{\\tabcolsep}{4pt}", vignetteText, fixed = TRUE))
stopifnot(grepl("bigTable = xtra_table(bigMatrix)", installedRText, fixed = TRUE))
stopifnot(!grepl("footnotesize", installedRText, fixed = TRUE))
stopifnot(!grepl("tabcolsep}{4pt", installedRText, fixed = TRUE))
stopifnot(grepl(
  "uncentered\n@\n\n\\FloatBarrier\n\n<<e32b, results='asis'>>=",
  vignetteText,
  fixed = TRUE
))

cat("Stage 18.12.6 longtable-default checks passed.\n")
