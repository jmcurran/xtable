source("R/xtra-table.R")
requiredFunctions = c(
  "set_latex_sanitizers",
  "set_latex_math_style_exponents",
  ".xtraApplyMathStyleExponents"
)
stopifnot(all(vapply(requiredFunctions, exists, logical(1), mode = "function")))
namespace = readLines("NAMESPACE", warn = FALSE)
stopifnot(
  "export(set_latex_sanitizers)" %in% namespace,
  "export(set_latex_math_style_exponents)" %in% namespace
)
stopifnot(file.exists("man/set_latex_sanitizers.Rd"))
stopifnot(file.exists("tests/test.xtra_table.sanitization.R"))
stopifnot(file.exists("review/stage17.11-xtra-table-sanitization.md"))
stopifnot(file.exists("review/stage17-gallery-parity-audit.md"))
cat("Stage 17.11 sanitisation and cell-formatting structural checks passed.\n")
