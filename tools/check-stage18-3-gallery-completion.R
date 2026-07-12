# Stage 18.3 gallery completion check.

originalPath = file.path("vignettes", "xtableGallery.Rnw")
parallelPath = file.path("vignettes", "xtraTableGallery.Rnw")
auditPath = file.path("review", "stage17-gallery-parity-audit.md")
reviewPath = file.path("review", "stage18.3-parallel-gallery-validation.md")

stopifnot(file.exists(originalPath))
stopifnot(file.exists(parallelPath))
stopifnot(file.exists(auditPath))
stopifnot(file.exists(reviewPath))

original = readLines(originalPath, warn = FALSE)
parallel = readLines(parallelPath, warn = FALSE)
audit = readLines(auditPath, warn = FALSE)
review = readLines(reviewPath, warn = FALSE)
auditText = paste(audit, collapse = " ")
reviewText = paste(review, collapse = " ")

# The historical gallery must remain unchanged throughout Stage 18.
originalHash = unname(tools::md5sum(originalPath))
expectedOriginalHash = "51af8d7ec59505f26adb7cdef15d2400"
stopifnot(identical(originalHash, expectedOriginalHash))

markers = sub(
  ".*STAGE18-EXAMPLE: (E[0-9]{2}).*",
  "\\1",
  grep("STAGE18-EXAMPLE: E[0-9]{2}", parallel, value = TRUE)
)
expected = sprintf("E%02d", 1:64)
stopifnot(identical(markers, expected))

headingPattern = "^\\\\(section|subsection|subsubsection)\\{"
originalHeadings = grep(headingPattern, original, value = TRUE)
parallelHeadings = grep(headingPattern, parallel, value = TRUE)
stopifnot(identical(originalHeadings, parallelHeadings))

stopifnot(!any(grepl("implementation placeholder", parallel, fixed = TRUE)))
stopifnot(any(grepl("set_latex_tabular_environment(\"longtable\")",
                       parallel, fixed = TRUE)))
stopifnot(any(grepl("set_latex_floating_environment(\"sidewaystable\")",
                       parallel, fixed = TRUE)))
stopifnot(any(grepl("set_latex_tabular_environment(\"tabularx\")",
                       parallel, fixed = TRUE)))
stopifnot(any(grepl("as_latex", parallel, fixed = TRUE)))
stopifnot(any(grepl("sessionInfo()", parallel, fixed = TRUE)))

requiredAuditPhrases = c(
  "Stage 18.2: complete parallel gallery implementation",
  "Stage 18.3: build and visual validation",
  "Stage 17--18 gallery-parity sequence is complete"
)
for (phrase in requiredAuditPhrases) {
  stopifnot(grepl(phrase, auditText, fixed = TRUE))
}

requiredReviewPhrases = c(
  "--visual-review-passed",
  "Visual review checklist",
  "No further xtra-table gallery stage is planned",
  "Validate parallel xtra table gallery"
)
for (phrase in requiredReviewPhrases) {
  stopifnot(grepl(phrase, reviewText, fixed = TRUE))
}

cat("Stage 18.3 gallery completion check passed.\n")
