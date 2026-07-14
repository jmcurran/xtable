#!/usr/bin/env Rscript

requiredFiles = c(
  "review/stage17-xtra-table-design.md",
  "review/stage17.1-xtra-table-design-specification.md"
)

missingFiles = requiredFiles[!file.exists(requiredFiles)]

if (length(missingFiles) > 0L) {
  stop(
    "Missing Stage 17.1 design file(s): ",
    paste(missingFiles, collapse = ", "),
    call. = FALSE
  )
}

design = paste(
  readLines(requiredFiles[[1L]], warn = FALSE),
  collapse = "\n"
)

requiredPatterns = c(
  "xtra_table\\(\\)",
  'class\\(x\\) = "xtra_table"',
  "construct table -> configure table -> render table -> output rendered text",
  "Rendering without output side effects",
  "equivalent hand-maintained",
  "Each 17\\.x step must add a Markdown review file",
  "Compatibility boundary",
  "17\\.2: base constructor",
  "17\\.5: minimal LaTeX renderer"
)

missingPatterns = requiredPatterns[
  !vapply(requiredPatterns, grepl, logical(1), x = design)
]

if (length(missingPatterns) > 0L) {
  stop(
    "Stage 17 design specification is missing required content matching: ",
    paste(missingPatterns, collapse = ", "),
    call. = FALSE
  )
}

cat("xtra_table design specification check passed.\n")
