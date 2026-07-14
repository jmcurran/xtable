### HTML companion gallery source audit

sourceFile = file.path("vignettes", "xtraTableHtmlGallery.Rmd")
stopifnot(file.exists(sourceFile))

source = paste(readLines(sourceFile, warn = FALSE), collapse = "\n")

requiredText = c(
  "rmarkdown::html_vignette",
  "mathjax: default",
  "Ordinary document mathematics",
  "Mathematical headings",
  "Mathematical cell contents",
  "set_html_table_attributes",
  "data-example",
  "aria-label",
  "$\\\\hat{\\\\beta}$",
  "$\\\\Pr(Y = 1 \\\\mid X)$",
  "$x < y$",
  "$a > b$",
  "$A \\\\& B$",
  "Works directly in HTML",
  "Requires HTML-specific treatment or further characterisation",
  "Intentionally LaTeX-only in the current interface",
  "longtable pagination and continuation headings",
  "LaTeX sanitiser overrides"
)

stopifnot(all(vapply(
  requiredText,
  grepl,
  logical(1),
  x = source,
  fixed = TRUE
)))

stopifnot(
  grepl("render_html(mathColumnTable)", source, fixed = TRUE),
  grepl("render_html(mathHeadingTable)", source, fixed = TRUE),
  grepl("render_html(mathCellTable)", source, fixed = TRUE),
  grepl("options(oldOptions)", source, fixed = TRUE)
)
