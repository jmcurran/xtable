#!/usr/bin/env Rscript

vignetteFile = file.path("vignettes", "xtraTableGallery.Rnw")
installedRnwFile = file.path("inst", "doc", "xtraTableGallery.Rnw")
installedRFile = file.path("inst", "doc", "xtraTableGallery.R")
testFile = file.path("tests", "test.xtra_table.gallery-layout.R")
reviewFile = file.path("review", "stage18.12.5-section-5-1-float-placement.md")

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
stopifnot(grepl("\\usepackage{placeins}", vignetteText, fixed = TRUE))
stopifnot(grepl("<<e32a, results='asis'>>=", vignetteText, fixed = TRUE))
stopifnot(grepl(
  "uncentered\n@\n\n\\FloatBarrier\n\n<<e32b, results='asis'>>=",
  vignetteText,
  fixed = TRUE
))
stopifnot(grepl(
  "centered\n@\n\n\\FloatBarrier\n\\newpage\n\\subsection{Column alignment}",
  vignetteText,
  fixed = TRUE
))
stopifnot(!grepl("<<e32, results='asis'>>=", vignetteText, fixed = TRUE))
stopifnot(!grepl("\\clearpage\n\\section{Format examples}", vignetteText, fixed = TRUE))
stopifnot(grepl("\\\\footnotesize\\\\setlength{\\\\tabcolsep}{4pt}", vignetteText, fixed = TRUE))
stopifnot(grepl("flatCompactDisplay = gsub(", vignetteText, fixed = TRUE))
stopifnot(grepl("renderer output itself is unchanged", vignetteText, fixed = TRUE))
stopifnot(grepl("sessionLines = capture.output(sessionInfo())", vignetteText, fixed = TRUE))
stopifnot(grepl("strwrap(sessionLines, width = 76, exdent = 2)", vignetteText, fixed = TRUE))
stopifnot(grepl("\\code{\\textbackslash{}usepackage", vignetteText, fixed = TRUE))
stopifnot(grepl("uncentered = xtra_table(anova(fm3))", installedRText, fixed = TRUE))
stopifnot(grepl("centered = xtra_table(anova(fm3))", installedRText, fixed = TRUE))
stopifnot(grepl("flatCompactDisplay = gsub(", installedRText, fixed = TRUE))
stopifnot(grepl("sessionLines = capture.output(sessionInfo())", installedRText, fixed = TRUE))

crowdedPatterns = c(
  "money = matrix(c(",
  "fixedData = data.frame(name =",
  "widthData = data.frame(One ="
)
stopifnot(!any(vapply(crowdedPatterns, grepl, logical(1), x = vignetteText, fixed = TRUE)))

cat("Stage 18.12.5 Section 5.1 float-placement checks passed.\n")
