# Parallel gallery structural coverage check.

originalPath = file.path("vignettes", "xtableGallery.Rnw")
parallelPath = file.path("vignettes", "xtraTableGallery.Rnw")
auditPath = file.path("review", "stage18.1-parallel-gallery-audit.md")
reviewPath = file.path("review", "stage18.2-parallel-gallery-implementation.md")

stopifnot(file.exists(originalPath))
stopifnot(file.exists(parallelPath))
stopifnot(file.exists(auditPath))
stopifnot(file.exists(reviewPath))

parallel = readLines(parallelPath, warn = FALSE)
audit = readLines(auditPath, warn = FALSE)

markers = sub(
  ".*STAGE18-EXAMPLE: (E[0-9]{2}).*",
  "\\1",
  grep("STAGE18-EXAMPLE: E[0-9]{2}", parallel, value = TRUE)
)
expected = sprintf("E%02d", 1:64)
stopifnot(identical(markers, expected))

# Every Stage 18.1 placeholder must have been replaced.
stopifnot(!any(grepl("implementation placeholder", parallel, fixed = TRUE)))
stopifnot(!any(grepl("Stage 18.2 will replace", parallel, fixed = TRUE)))

# The parallel gallery must retain the original heading hierarchy.
headingPattern = "^\\\\(section|subsection|subsubsection)\\{"
originalHeadings = grep(headingPattern,
                        readLines(originalPath, warn = FALSE), value = TRUE)
parallelHeadings = grep(headingPattern, parallel, value = TRUE)
stopifnot(identical(originalHeadings, parallelHeadings))

# Substantive implementation chunks must now be present.
chunkStarts = grep("^<<[^>]+>>=", parallel, value = TRUE)
stopifnot(length(chunkStarts) >= 50L)
stopifnot(any(grepl("xtra_table.output", parallel, fixed = TRUE)))
stopifnot(any(grepl("set_latex_tabular_environment", parallel, fixed = TRUE)))
stopifnot(any(grepl("add_heading_row", parallel, fixed = TRUE)))
stopifnot(any(grepl("print_xtra_table", parallel, fixed = TRUE)))
stopifnot(any(grepl("as_latex", parallel, fixed = TRUE)))

# Historical-only treatments must be explicit rather than silently omitted.
historicalPhrases = c(
  "intermediate \\code{xtableFtable} object",
  "historical \\code{xalign()}",
  "historical \\code{auto = TRUE}",
  "no mutating \\code{autoformat()}",
  "historical gallery reassigns the \\code{align} attribute"
)
for (phrase in historicalPhrases) {
  stopifnot(any(grepl(phrase, parallel, fixed = TRUE)))
}

# The Stage 18.1 audit remains the authoritative 64-row inventory.
auditIds = sub(
  "^\\| (E[0-9]{2}) \\|.*",
  "\\1",
  grep("^\\| E[0-9]{2} \\|", audit, value = TRUE)
)
stopifnot(identical(auditIds, expected))

cat("Parallel gallery coverage check passed.\n")
