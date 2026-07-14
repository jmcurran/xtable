requiredFiles = c(
  "R/xtra-table.R",
  "tests/test.xtra_table.formatting.R",
  "review/stage17.4-xtra-table-formatting-verbs.md",
  "man/set_alignment.Rd",
  "man/format_digits.Rd",
  "man/set_display.Rd",
  "man/set_missing_value.Rd"
)
stopifnot(all(file.exists(requiredFiles)))

sourceText = paste(readLines("R/xtra-table.R", warn = FALSE), collapse = "\n")
for (name in c("set_alignment", "format_digits", "set_display", "set_missing_value")) {
  stopifnot(grepl(paste0(name, " = function\\("), sourceText))
}

namespaceText = paste(readLines("NAMESPACE", warn = FALSE), collapse = "\n")
for (name in c("set_alignment", "format_digits", "set_display", "set_missing_value")) {
  stopifnot(grepl(paste0('"', name, '"'), namespaceText, fixed = TRUE))
}
