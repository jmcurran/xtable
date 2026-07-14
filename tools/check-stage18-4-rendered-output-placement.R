sourceFile = "R/xtra-table.R"
vignetteFile = "vignettes/xtraTableGallery.Rnw"
originalFile = "vignettes/xtableGallery.Rnw"
namespaceFile = "NAMESPACE"

stopifnot(
  file.exists(sourceFile),
  file.exists(vignetteFile),
  file.exists(originalFile),
  file.exists(namespaceFile)
)

sourceText = paste(readLines(sourceFile, warn = FALSE), collapse = "\n")
vignetteText = paste(readLines(vignetteFile, warn = FALSE), collapse = "\n")
originalText = paste(readLines(originalFile, warn = FALSE), collapse = "\n")
namespaceText = paste(readLines(namespaceFile, warn = FALSE), collapse = "\n")

stopifnot(
  grepl('class = c("xtra_table_latex", "character")', sourceText, fixed = TRUE),
  grepl('class = c("xtra_table_html", "character")', sourceText, fixed = TRUE),
  grepl("print.xtra_table_latex = function", sourceText, fixed = TRUE),
  grepl("print.xtra_table_html = function", sourceText, fixed = TRUE),
  grepl('getOption("xtra_table.floating", TRUE)', sourceText, fixed = TRUE),
  grepl('S3method("print", "xtra_table_latex")', namespaceText, fixed = TRUE),
  grepl('S3method("print", "xtra_table_html")', namespaceText, fixed = TRUE)
)

stopifnot(
  grepl("options(xtable.floating = FALSE)", originalText, fixed = TRUE),
  grepl("xtra_table.output = \"latex\"", vignetteText, fixed = TRUE),
  grepl("xtra_table.floating = FALSE", vignetteText, fixed = TRUE)
)

automaticStart = regexpr("% STAGE18-EXAMPLE: E21", vignetteText, fixed = TRUE)[1]
automaticEnd = regexpr("% STAGE18-EXAMPLE: E25", vignetteText, fixed = TRUE)[1]
stopifnot(
  automaticStart > 0L,
  automaticEnd > automaticStart
)
automaticText = substr(vignetteText, automaticStart, automaticEnd - 1L)
stopifnot(
  !grepl("cat(render_latex", automaticText, fixed = TRUE),
  grepl("cat(render_latex(flatCompactSource)", vignetteText, fixed = TRUE)
)

introStart = regexpr("% STAGE18-EXAMPLE: E01", vignetteText, fixed = TRUE)[1]
galleryStart = regexpr("\\section{Gallery}", vignetteText, fixed = TRUE)[1]
introText = substr(vignetteText, introStart, galleryStart - 1L)
stopifnot(
  !grepl("xtra_table(", introText, fixed = TRUE),
  !grepl("render_latex", introText, fixed = TRUE)
)

cat("Stage 18.4 rendered-output and placement check passed.\n")
