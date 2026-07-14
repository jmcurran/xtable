requiredFiles = c(
  "R/xtra-table.R",
  "man/render_latex.Rd",
  "man/xtra-table-internal.Rd",
  "tests/test.xtra_table.latex-renderer.R",
  "review/stage17-xtra-table-design.md",
  "review/stage17.5-xtra-table-latex-renderer.md"
)

missingFiles = requiredFiles[!file.exists(requiredFiles)]
if (length(missingFiles) > 0L) {
  stop("Missing xtra_table LaTeX renderer files: ", paste(missingFiles, collapse = ", "))
}

sourceText = paste(readLines("R/xtra-table.R", warn = FALSE), collapse = "\n")
namespaceText = paste(readLines("NAMESPACE", warn = FALSE), collapse = "\n")
designText = paste(readLines("review/stage17-xtra-table-design.md", warn = FALSE), collapse = "\n")
testText = paste(readLines("tests/test.xtra_table.latex-renderer.R", warn = FALSE), collapse = "\n")

requiredSource = c(
  "render_latex = function(x)",
  ".xtraResolveLatexAlignment = function(x)",
  ".xtraFormatLatexCells = function(x)",
  ".xtraFormatLatexValue = function(value, display, digits)",
  ".xtraEscapeLatex = function(x)"
)

for (pattern in requiredSource) {
  if (!grepl(pattern, sourceText, fixed = TRUE)) {
    stop("Missing Stage 17.5 source definition: ", pattern)
  }
}

if (!grepl('"render_latex"', namespaceText, fixed = TRUE)) {
  stop("NAMESPACE does not export render_latex.")
}

if (!grepl("identical(rendered, expected)", testText, fixed = TRUE) ||
    !grepl("identical(render_latex(xtra_table(defaultData)), defaultExpected)", testText, fixed = TRUE)) {
  stop("The Stage 17.5 exact-output tests are incomplete.")
}

if (!grepl("The initial renderer always emits", designText, fixed = TRUE)) {
  stop("The Stage 17 design document is missing the resolved Stage 17.5 contract.")
}

if (grepl("print.xtra_table", sourceText, fixed = TRUE) ||
    grepl("write_xtra_table = function", sourceText, fixed = TRUE)) {
  stop("Stage 17.5 must not add printing or file-writing behaviour.")
}

cat("xtra_table LaTeX renderer checks passed.\n")
