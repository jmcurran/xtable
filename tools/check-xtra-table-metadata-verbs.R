requiredFiles = c(
  "R/xtra-table.R",
  "man/set_caption.Rd",
  "man/set_label.Rd",
  "man/xtra-table-internal.Rd",
  "tests/test.xtra_table.metadata.R",
  "review/stage17-xtra-table-design.md",
  "review/stage17.3-xtra-table-metadata-verbs.md",
  "NAMESPACE"
)

missingFiles = requiredFiles[!file.exists(requiredFiles)]
if (length(missingFiles) > 0) {
  stop(
    "Missing xtra_table metadata verb files: ",
    paste(missingFiles, collapse = ", "),
    call. = FALSE
  )
}

readFile = function(path) {
  paste(readLines(path, warn = FALSE), collapse = "\n")
}

sourceText = readFile("R/xtra-table.R")
captionRdText = readFile("man/set_caption.Rd")
labelRdText = readFile("man/set_label.Rd")
internalRdText = readFile("man/xtra-table-internal.Rd")
testText = readFile("tests/test.xtra_table.metadata.R")
designText = readFile("review/stage17-xtra-table-design.md")
reviewText = readFile("review/stage17.3-xtra-table-metadata-verbs.md")
namespaceText = readFile("NAMESPACE")

requiredSourcePatterns = c(
  "#' Validate an xtra table object",
  "#' Set an xtra table caption",
  "#' Set an xtra table label",
  "#' @param caption",
  "#' @param label",
  "#' @return",
  "#' @examples",
  "#' @export",
  "\\.xtraValidateObject = function\\(x\\)",
  "set_caption = function\\(x, caption\\)",
  "set_label = function\\(x, label\\)",
  "caption must be NULL or a non-missing character value\\.",
  "label must be NULL or a non-missing character value\\.",
  "x is not a valid xtra_table object\\."
)

for (pattern in requiredSourcePatterns) {
  if (!grepl(pattern, sourceText)) {
    stop("Missing source pattern: ", pattern, call. = FALSE)
  }
}

requiredCaptionRdPatterns = c(
  "\\\\name\\{set_caption\\}",
  "\\\\alias\\{set_caption\\}",
  "set_caption\\(x, caption\\)",
  "\\\\arguments\\{",
  "\\\\value\\{",
  "\\\\examples\\{"
)

for (pattern in requiredCaptionRdPatterns) {
  if (!grepl(pattern, captionRdText)) {
    stop("Missing set_caption Rd pattern: ", pattern, call. = FALSE)
  }
}

requiredLabelRdPatterns = c(
  "\\\\name\\{set_label\\}",
  "\\\\alias\\{set_label\\}",
  "set_label\\(x, label\\)",
  "\\\\arguments\\{",
  "\\\\value\\{",
  "\\\\examples\\{"
)

for (pattern in requiredLabelRdPatterns) {
  if (!grepl(pattern, labelRdText)) {
    stop("Missing set_label Rd pattern: ", pattern, call. = FALSE)
  }
}

if (!grepl("\\\\alias\\{\\.xtraValidateObject\\}", internalRdText)) {
  stop("The internal validator is not documented.", call. = FALSE)
}

requiredTestPatterns = c(
  "set_caption\\(\"Regression results\"\\)",
  "set_label\\(\"regression-results\"\\)",
  "set_caption\\(NULL\\)",
  "set_label\\(NULL\\)",
  "invalidCaptionValues",
  "invalidLabelValues",
  "x is not a valid xtra_table object\\."
)

for (pattern in requiredTestPatterns) {
  if (!grepl(pattern, testText)) {
    stop("Missing test pattern: ", pattern, call. = FALSE)
  }
}

for (exportName in c("set_caption", "set_label")) {
  exportPattern = paste0('"', exportName, '"')
  if (!grepl(exportPattern, namespaceText, fixed = TRUE)) {
    stop(exportName, " is not exported in NAMESPACE.", call. = FALSE)
  }
}

if (!grepl("Resolved Stage 17.3 metadata verbs", designText, fixed = TRUE)) {
  stop("The authoritative design does not record the Stage 17.3 decisions.",
       call. = FALSE)
}

if (!grepl("Renderer independence", reviewText, fixed = TRUE)) {
  stop("The Stage 17.3 review does not describe renderer independence.",
       call. = FALSE)
}

source("R/xtra-table.R", local = TRUE)
exampleData = data.frame(a = 1:2, b = c("x", "y"))
original = xtra_table(exampleData)
configured = original |>
  set_caption("Example") |>
  set_label("example-table")

stopifnot(
  identical(configured$table$caption, "Example"),
  identical(configured$table$label, "example-table"),
  is.null(original$table$caption),
  is.null(original$table$label),
  identical(configured$data, exampleData),
  identical(configured$renderers, original$renderers)
)

cat("xtra_table metadata verb checks passed.\n")
