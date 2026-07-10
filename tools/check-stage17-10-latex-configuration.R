source("R/xtra-table.R")
required = c(
  "set_latex_floating", "set_latex_floating_environment",
  "set_latex_placement", "set_latex_environments", "set_latex_alignment",
  "set_latex_table_commands", "set_latex_caption_position",
  ".xtraResolveLatexConfiguration"
)
stopifnot(all(vapply(required, exists, logical(1), mode = "function")))
namespace = readLines("NAMESPACE", warn = FALSE)
stopifnot(all(vapply(required[1:7], function(x) any(grepl(x, namespace, fixed=TRUE)), logical(1))))
stopifnot(file.exists("man/set_latex_floating.Rd"))
stopifnot(file.exists("tests/test.xtra_table.latex-configuration.R"))
stopifnot(file.exists("review/stage17.10-xtra-table-latex-configuration.md"))
cat("Stage 17.10 LaTeX configuration structural checks passed.\n")
