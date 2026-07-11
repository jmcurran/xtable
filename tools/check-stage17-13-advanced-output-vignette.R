requiredFiles = c(
  "R/xtra-table.R",
  "tests/test.xtra_table.advanced-structures-output.R",
  "tests/test.xtra_table.ftable.R",
  "man/set_latex_tabular_environment.Rd",
  "man/render_table.Rd",
  "man/as_latex.Rd",
  "vignettes/xtraTableGallery.Rnw",
  "review/stage17.13-xtra-table-advanced-output-vignette.md"
)
stopifnot(all(file.exists(requiredFiles)))

sourceText = paste(readLines("R/xtra-table.R", warn = FALSE), collapse = "\n")
requiredFunctions = c(
  "set_latex_tabular_environment = function",
  "set_latex_width = function",
  "set_latex_scalebox = function",
  "set_latex_longtable_continuation = function",
  "render_table = function",
  "print_xtra_table = function",
  "write_xtra_table = function",
  "as_latex = function",
  ".xtraFtableSpecification = function"
)
stopifnot(all(vapply(requiredFunctions, grepl, logical(1), x = sourceText, fixed = TRUE)))

namespace = readLines("NAMESPACE", warn = FALSE)
requiredExports = c(
  "export(set_latex_tabular_environment)",
  "export(set_latex_width)",
  "export(set_latex_scalebox)",
  "export(set_latex_longtable_continuation)",
  "export(render_table)",
  "export(print_xtra_table)",
  "export(write_xtra_table)",
  "export(as_latex)"
)
stopifnot(all(requiredExports %in% namespace))

stopifnot(!file.exists("tests/xtable.html"), !file.exists("tests/xtable.tex"))
