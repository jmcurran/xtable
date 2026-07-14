### Stage 19.6 HTML gallery source audit

sourceFile = file.path("vignettes", "xtraTableHtmlGallery.Rmd")
stopifnot(file.exists(sourceFile))
source = paste(readLines(sourceFile, warn = FALSE), collapse = "\n")

required = c(
  "sourceMatrix = matrix(",
  "set_alignment(c(\"left\", \"center\", \"right\"))",
  "format_digits(c(0, 1, 0))",
  "set_html_math_style_exponents(\"UTF-8\")",
  "xtra-vertical-rules",
  "set_horizontal_rules(c(-1, 0, 1, 3), style = \"booktabs\")",
  "Overriding style defaults with custom CSS",
  "Confirmed escaping limitation"
)

stopifnot(all(vapply(required, grepl, logical(1), x = source, fixed = TRUE)))
