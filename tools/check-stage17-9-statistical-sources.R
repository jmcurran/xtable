source("R/xtra-table.R")

requiredHelpers = c(
  ".xtraSourceSpecification",
  ".xtraAnovaSpecification",
  ".xtraAovListSpecification",
  ".xtraCoefficientSpecification",
  ".xtraPrcompSpecification"
)
stopifnot(all(vapply(requiredHelpers, exists, logical(1), mode = "function")))

sourceText = paste(readLines("R/xtra-table.R", warn = FALSE), collapse = "\n")
adapterText = paste(vapply(requiredHelpers, function(name) {
  paste(deparse(get(name)), collapse = "\n")
}, character(1)), collapse = "\n")
stopifnot(!grepl("xtable\\(", adapterText))
stopifnot(grepl('inherits\\(x, "anova"\\)', sourceText))
stopifnot(grepl('inherits\\(x, "aovlist"\\)', sourceText))
stopifnot(grepl('inherits\\(x, "lm"\\)', sourceText))
stopifnot(grepl('inherits\\(x, "glm"\\)', sourceText))
stopifnot(grepl('inherits\\(x, "prcomp"\\)', sourceText))
stopifnot(file.exists("tests/test.xtra_table.statistical-sources.R"))
stopifnot(file.exists("review/stage17.9-xtra-table-statistical-sources.md"))
cat("Stage 17.9 statistical-source structural checks passed.\n")
