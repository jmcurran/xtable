source("R/xtra-table.R")
requiredFunctions = c(
  "set_horizontal_rules", "set_name_rotation", "add_heading_row",
  ".xtraValidHeadingRow", ".xtraLatexRule", ".xtraLatexHeadingRows",
  ".xtraHtmlHeadingRows"
)
stopifnot(all(vapply(requiredFunctions, exists, logical(1), mode = "function")))
namespace = readLines("NAMESPACE", warn = FALSE)
stopifnot(
  "export(set_horizontal_rules)" %in% namespace,
  "export(set_name_rotation)" %in% namespace,
  "export(add_heading_row)" %in% namespace
)
requiredFiles = c(
  "man/set_horizontal_rules.Rd", "man/set_name_rotation.Rd",
  "man/add_heading_row.Rd", "tests/test.xtra_table.rules-headings-structure.R",
  "review/stage17.12-xtra-table-rules-headings-structure.md",
  "review/stage17-gallery-parity-audit.md"
)
stopifnot(all(file.exists(requiredFiles)))
cat("Stage 17.12 rules, headings and structure checks passed.\n")
