requiredFiles = c(
  "R/xtra-table.R",
  "NAMESPACE",
  "man/include_row_names.Rd",
  "man/include_column_names.Rd",
  "tests/test.xtra_table.name-inclusion.R",
  "review/stage17-gallery-parity-audit.md",
  "review/stage17.7-xtra-table-name-inclusion.md",
  "review/stage17.7-context.md"
)

missingFiles = requiredFiles[!file.exists(requiredFiles)]
if (length(missingFiles) > 0L) {
  stop("Missing xtra_table name-inclusion files: ", paste(missingFiles, collapse = ", "))
}

sourceText = paste(readLines("R/xtra-table.R", warn = FALSE), collapse = "\n")
namespaceText = paste(readLines("NAMESPACE", warn = FALSE), collapse = "\n")
rowManual = paste(readLines("man/include_row_names.Rd", warn = FALSE), collapse = "\n")
columnManual = paste(readLines("man/include_column_names.Rd", warn = FALSE), collapse = "\n")
testText = paste(
  readLines("tests/test.xtra_table.name-inclusion.R", warn = FALSE),
  collapse = "\n"
)
auditText = paste(
  readLines("review/stage17-gallery-parity-audit.md", warn = FALSE),
  collapse = "\n"
)
reviewText = paste(
  readLines("review/stage17.7-xtra-table-name-inclusion.md", warn = FALSE),
  collapse = "\n"
)

requiredDefinitions = c(
  "include_row_names = function(x, include = TRUE)",
  "omit_row_names = function(x)",
  "include_column_names = function(x, include = TRUE)",
  "include_col_names = include_column_names",
  "omit_column_names = function(x)",
  "omit_col_names = omit_column_names"
)

for (definition in requiredDefinitions) {
  if (!grepl(definition, sourceText, fixed = TRUE)) {
    stop("Missing Stage 17.7 source definition: ", definition)
  }
}

requiredExports = c(
  "include_row_names",
  "omit_row_names",
  "include_column_names",
  "include_col_names",
  "omit_column_names",
  "omit_col_names"
)

for (name in requiredExports) {
  pattern = paste0('"', name, '"')
  if (!grepl(pattern, namespaceText, fixed = TRUE)) {
    stop("NAMESPACE does not export ", name, ".")
  }
}

requiredRowManual = c(
  "\\alias{include_row_names}",
  "\\alias{omit_row_names}",
  "include_row_names(x, include = TRUE)",
  "omit_row_names(x)"
)

for (pattern in requiredRowManual) {
  if (!grepl(pattern, rowManual, fixed = TRUE)) {
    stop("Incomplete row-name manual page: ", pattern)
  }
}

requiredColumnManual = c(
  "\\alias{include_column_names}",
  "\\alias{include_col_names}",
  "\\alias{omit_column_names}",
  "\\alias{omit_col_names}",
  "include_column_names(x, include = TRUE)",
  "include_col_names(x, include = TRUE)"
)

for (pattern in requiredColumnManual) {
  if (!grepl(pattern, columnManual, fixed = TRUE)) {
    stop("Incomplete column-name manual page: ", pattern)
  }
}

requiredTests = c(
  "expectedState = list(",
  "identical(render_latex(object), expectedLatex[[name]])",
  "identical(render_html(object), expectedHtml[[name]])",
  "include_row_names(original, FALSE)",
  "include_col_names(original, FALSE)",
  "omit_row_names(original)",
  "omit_col_names(original)"
)

for (pattern in requiredTests) {
  if (!grepl(pattern, testText, fixed = TRUE)) {
    stop("Incomplete Stage 17.7 focused tests: ", pattern)
  }
}

requiredAudit = c(
  "Basic suppression of row names",
  "Basic suppression of column names",
  "Suppression of both row and column names",
  "Stage 17.10",
  "Stage 17.12"
)

for (pattern in requiredAudit) {
  if (!grepl(pattern, auditText, fixed = TRUE)) {
    stop("Incomplete gallery-parity audit: ", pattern)
  }
}

if (!grepl("API decision", reviewText, fixed = TRUE) ||
    !grepl("include = TRUE", reviewText, fixed = TRUE) ||
    !grepl("convenience", reviewText, fixed = TRUE)) {
  stop("The Stage 17.7 review does not record the API decision.")
}

if (!grepl("includeRowNames = TRUE", sourceText, fixed = TRUE) ||
    !grepl("includeColumnNames = TRUE", sourceText, fixed = TRUE)) {
  stop("The constructor name-inclusion defaults have changed.")
}

if (!grepl("if (x$table$includeColumnNames)", sourceText, fixed = TRUE) ||
    !grepl("if (x$table$includeRowNames)", sourceText, fixed = TRUE)) {
  stop("The renderers no longer depend on the established inclusion state.")
}

cat("xtra_table name-inclusion structural checks passed.\n")
