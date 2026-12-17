### Renderer-independent xtra_table alignment resolution

library(xtable)

resolveAlignment = getFromNamespace(".xtraResolveAlignment", "xtable")
resolveLatexAlignment = getFromNamespace(
  ".xtraResolveLatexAlignment",
  "xtable"
)
resolveHtmlAlignment = getFromNamespace(
  ".xtraResolveHtmlAlignment",
  "xtable"
)

sourceData = data.frame(
  label = c("A", "B"),
  count = c(1L, 2L),
  estimate = c(1.25, 2.5),
  selected = c(TRUE, FALSE),
  group = factor(c("x", "y")),
  stringsAsFactors = FALSE
)

defaultTable = xtra_table(sourceData)
expectedDefault = c(
  "left", "left", "right", "right", "right", "left"
)

stopifnot(identical(resolveAlignment(defaultTable), expectedDefault))
stopifnot(identical(
  resolveLatexAlignment(defaultTable),
  c("l", "l", "r", "r", "r", "l")
))
stopifnot(identical(resolveHtmlAlignment(defaultTable), expectedDefault))

explicitTable = defaultTable |>
  set_alignment(c(
    "center", "right", "left", "center", "left", "right"
  ))
expectedExplicit = c(
  "center", "right", "left", "center", "left", "right"
)

stopifnot(identical(resolveAlignment(explicitTable), expectedExplicit))
stopifnot(identical(
  resolveLatexAlignment(explicitTable),
  c("c", "r", "l", "c", "l", "r")
))
stopifnot(identical(resolveHtmlAlignment(explicitTable), expectedExplicit))

withoutRowNames = defaultTable |>
  omit_row_names()
expectedWithoutRowNames = expectedDefault[-1L]

stopifnot(identical(
  resolveAlignment(withoutRowNames),
  expectedWithoutRowNames
))
stopifnot(identical(
  resolveLatexAlignment(withoutRowNames),
  c("l", "r", "r", "r", "l")
))
stopifnot(identical(
  resolveHtmlAlignment(withoutRowNames),
  expectedWithoutRowNames
))

rowNameAligned = defaultTable |>
  set_alignment(c(
    "center", "left", "right", "right", "right", "left"
  ))
stopifnot(identical(resolveAlignment(rowNameAligned)[1L], "center"))

htmlSpecified = defaultTable |>
  set_html_column_specification("r|c|l|c|r|l")
expectedHtmlSpecification = c(
  "right", "center", "left", "center", "right", "left"
)
stopifnot(identical(
  resolveHtmlAlignment(htmlSpecified),
  expectedHtmlSpecification
))
stopifnot(identical(resolveAlignment(htmlSpecified), expectedDefault))

latexBefore = unclass(render_latex(explicitTable))
htmlBefore = unclass(render_html(explicitTable))
stopifnot(grepl("\\begin{tabular}{crlclr}", latexBefore, fixed = TRUE))
stopifnot(grepl('text-align: center;', htmlBefore, fixed = TRUE))
stopifnot(identical(unclass(render_latex(explicitTable)), latexBefore))
stopifnot(identical(unclass(render_html(explicitTable)), htmlBefore))
