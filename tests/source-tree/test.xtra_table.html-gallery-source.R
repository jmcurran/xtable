### HTML companion gallery source audit

sourceFile = file.path("vignettes", "xtraTableHtmlGallery.Rmd")
stopifnot(file.exists(sourceFile))
source = paste(readLines(sourceFile, warn = FALSE), collapse = "\n")

requiredText = c(
  "rmarkdown::html_vignette",
  "title: \"The xtra_table HTML Gallery\"",
  "%\\VignetteIndexEntry{The xtra_table HTML Gallery}",
  "mathjax: default",
  "sourceMatrix = matrix(",
  "Statistical model examples",
  "fm1 = aov(",
  "fm2 = lm(",
  "fm3 = glm(",
  "pr1 = prcomp(",
  "xtra_table(fit)",
  "Column alignment",
  "Ordinary column headings use the same resolved alignment",
  "set_alignment(c(\"right\", \"left\", \"center\", \"right\"))",
  "set_alignment(\"rlcr\")",
  "Number of digits and display format",
  "set_display(\"ssfs\")",
  "format_digits(c(0, 0, 1, 0))",
  "Automatic exponent formatting",
  "set_html_math_style_exponents(\"UTF-8\")",
  "Vertical rules",
  "row-name column is a displayed",
  "set_html_column_specification(\"|l|c|r|\")",
  "Horizontal rule positions and thickness",
  "set_horizontal_rules(c(-1, 0, 1, 3), style = \"booktabs\")",
  "Overriding style defaults with custom CSS",
  "set_html_css(\"",
  "set_html_table_attributes",
  "aria-label",
  "Mathematical content",
  "HTML-sensitive mathematical operators",
  "$x < y$",
  "$a > b$",
  "$A \\\\& B$",
  "Current HTML-specific limitations",
  "longtable pagination, sideways tables",
  "raw LaTeX commands",
  "options(oldOptions)"
)

missingText = requiredText[!vapply(
  requiredText,
  grepl,
  logical(1),
  x = source,
  fixed = TRUE
)]

if (length(missingText) > 0L) {
  stop(
    "HTML gallery source is missing required text: ",
    paste(shQuote(missingText), collapse = ", ")
  )
}
