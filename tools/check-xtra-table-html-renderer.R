requiredFiles = c(
  "R/xtra-table.R",
  "man/render_html.Rd",
  "man/xtra-table-internal.Rd",
  "tests/test.xtra_table.html-renderer.R",
  "review/stage17-xtra-table-design.md",
  "review/stage17.6-xtra-table-html-renderer.md"
)

missingFiles = requiredFiles[!file.exists(requiredFiles)]
if (length(missingFiles) > 0L) {
  stop("Missing xtra_table HTML renderer files: ", paste(missingFiles, collapse = ", "))
}

sourceText = paste(readLines("R/xtra-table.R", warn = FALSE), collapse = "\n")
namespaceText = paste(readLines("NAMESPACE", warn = FALSE), collapse = "\n")
designText = paste(readLines("review/stage17-xtra-table-design.md", warn = FALSE), collapse = "\n")
testText = paste(readLines("tests/test.xtra_table.html-renderer.R", warn = FALSE), collapse = "\n")

requiredSource = c(
  "render_html = function(x)",
  ".xtraResolveHtmlAlignment = function(x)",
  ".xtraFormatHtmlCells = function(x)",
  ".xtraFormatHtmlValue = function(value, display, digits)",
  ".xtraEscapeHtml = function(x)"
)

for (pattern in requiredSource) {
  if (!grepl(pattern, sourceText, fixed = TRUE)) {
    stop("Missing Stage 17.6 source definition: ", pattern)
  }
}

if (!grepl('"render_html"', namespaceText, fixed = TRUE)) {
  stop("NAMESPACE does not export render_html.")
}

if (!grepl("identical(rendered, expected)", testText, fixed = TRUE) ||
    !grepl("identical(render_html(xtra_table(defaultData)), defaultExpected)", testText, fixed = TRUE)) {
  stop("The Stage 17.6 exact-output tests are incomplete.")
}

if (!grepl("Stage 17.6 confirms", designText, fixed = TRUE)) {
  stop("The Stage 17 design document is missing the resolved Stage 17.6 contract.")
}

if (grepl("print.xtra_table", sourceText, fixed = TRUE) ||
    grepl("write_xtra_table = function", sourceText, fixed = TRUE)) {
  stop("Stage 17.6 must not add printing or file-writing behaviour.")
}

cat("xtra_table HTML renderer checks passed.\n")
