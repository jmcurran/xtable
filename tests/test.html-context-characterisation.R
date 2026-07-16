### Characterisation tests for historical and xtra_table HTML contexts
###
### These tests intentionally record current HTML text, attribute, raw-markup,
### and structural behaviour. They must not be changed to express preferred
### HTML5 output until the corresponding production behaviour is deliberately
### revised in a later stage.

library(xtable)

assertIdentical = function(actual, expected, label) {
  if (!identical(actual, expected)) {
    cat("\nUnexpected value for ", label, "\n", sep = "")
    cat("--- actual ---\n")
    cat(actual, "\n", sep = "")
    cat("--- expected ---\n")
    cat(expected, "\n", sep = "")
    stop("HTML context characterisation changed: ", label, call. = FALSE)
  }
}

assertContains = function(actual, expected, label) {
  if (!grepl(expected, actual, fixed = TRUE)) {
    cat("\nMissing expected fragment for ", label, "\n", sep = "")
    cat("--- actual ---\n")
    cat(actual, "\n", sep = "")
    cat("--- expected fragment ---\n")
    cat(expected, "\n", sep = "")
    stop(
      "HTML context characterisation no longer contains expected fragment: ",
      label,
      call. = FALSE
    )
  }
}

assertNotContains = function(actual, unexpected, label) {
  if (grepl(unexpected, actual, fixed = TRUE)) {
    stop(
      "HTML context characterisation unexpectedly contains fragment: ",
      label,
      call. = FALSE
    )
  }
}

## Historical print.xtable() text and attribute contexts ----------------------

historicalData = data.frame(
  check.names = FALSE,
  "A<&\"'" = c("cell <&>\"'", NA_character_),
  row.names = c("row <&>\"'", "row two")
)

historicalTable = xtable(
  historicalData,
  caption = "caption <&>\"'",
  label = "label <&>\"'"
)

historicalHtml = print(
  historicalTable,
  type = "html",
  NA.string = "missing <&>\"'",
  comment = FALSE,
  print.results = FALSE
)

## Ordinary headings, row names, cells, and NA text escape &, <, and > only.
assertContains(
  historicalHtml,
  "<th> A&lt;&amp;\"' </th>",
  "historical column-name text escaping"
)
assertContains(
  historicalHtml,
  "<td align=\"right\"> row &lt;&amp;&gt;\"' </td>",
  "historical row-name text escaping"
)
assertContains(
  historicalHtml,
  "<td> cell &lt;&amp;&gt;\"' </td>",
  "historical body-cell text escaping"
)
assertContains(
  historicalHtml,
  "<td> missing &lt;&amp;&gt;\"' </td>",
  "historical missing-value text escaping"
)

## Captions and labels are inserted as historical raw markup contexts.
assertContains(
  historicalHtml,
  "<caption align=\"bottom\"> caption <&>\"' </caption>",
  "historical raw caption context"
)
assertContains(
  historicalHtml,
  "<a name=label <&>\"'></a>",
  "historical unquoted raw label context"
)

customSanitized = print(
  historicalTable,
  type = "html",
  sanitize.text.function = function(x) paste0("TEXT[", x, "]"),
  sanitize.rownames.function = function(x) paste0("ROW[", x, "]"),
  sanitize.colnames.function = function(x) paste0("COL[", x, "]"),
  comment = FALSE,
  print.results = FALSE
)

assertContains(customSanitized, "<th> COL[A<&\"'] </th>", "custom column sanitizer")
assertContains(customSanitized, "<td align=\"right\"> ROW[row <&>\"'] </td>", "custom row-name sanitizer")
assertContains(customSanitized, "<td> TEXT[cell <&>\"'] </td>", "custom cell sanitizer")

rawAttributes = print(
  xtable(data.frame(value = 1)),
  type = "html",
  html.table.attributes = paste0(
    'class="xtable" id="raw-table" data-role="results" ',
    'aria-label="Raw results" style="width: 75%" ',
    'width="75%" cellspacing="0" cellpadding="2"'
  ),
  comment = FALSE,
  print.results = FALSE
)

assertContains(
  rawAttributes,
  paste0(
    '<table class="xtable" id="raw-table" data-role="results" ',
    'aria-label="Raw results" style="width: 75%" ',
    'width="75%" cellspacing="0" cellpadding="2">'
  ),
  "historical raw table attributes"
)

rawRowCommand = print(
  xtable(data.frame(value = c(1, 2))),
  type = "html",
  add.to.row = list(
    pos = list(0),
    command = "<tr class=\"raw-command\"><td colspan=\"2\">raw & markup</td></tr>\n"
  ),
  comment = FALSE,
  print.results = FALSE
)

assertContains(
  rawRowCommand,
  "<tr class=\"raw-command\"><td colspan=\"2\">raw & markup</td></tr>",
  "historical raw add.to.row markup"
)

headingData = setNames(
  data.frame(1, 2, 3, check.names = FALSE),
  c("", "duplicate", "duplicate")
)

headingHtml = print(
  xtable(headingData),
  type = "html",
  include.rownames = FALSE,
  comment = FALSE,
  print.results = FALSE
)

assertContains(
  headingHtml,
  "<tr> <th>  </th> <th> duplicate </th> <th> duplicate </th>  </tr>",
  "blank and duplicate historical headings"
)

## xtra_table HTML text, attribute, and structural contexts ------------------

xtraData = data.frame(
  check.names = FALSE,
  "heading <&>\"'" = c("cell <&>\"'", "second"),
  logical = c(TRUE, FALSE),
  numeric = c(Inf, -Inf),
  row.names = c("row <&>\"'", "row two")
)

xtraHtml = xtra_table(xtraData) |>
  set_caption("caption <&>\"'") |>
  set_label("label <&>\"'") |>
  render_html() |>
  unclass()

assertContains(
  xtraHtml,
  '<table id="label &lt;&amp;&gt;&quot;&#39;">',
  "xtra_table escaped id attribute"
)
assertContains(
  xtraHtml,
  "<caption>caption &lt;&amp;&gt;&quot;&#39;</caption>",
  "xtra_table escaped caption"
)
assertContains(
  xtraHtml,
  "<th scope=\"col\" style=\"text-align: left;\">heading &lt;&amp;&gt;&quot;&#39;</th>",
  "xtra_table escaped column heading"
)
assertContains(
  xtraHtml,
  "<th scope=\"row\" style=\"text-align: left;\">row &lt;&amp;&gt;&quot;&#39;</th>",
  "xtra_table escaped row name"
)
assertContains(
  xtraHtml,
  "<td style=\"text-align: left;\">cell &lt;&amp;&gt;&quot;&#39;</td>",
  "xtra_table escaped cell"
)
assertContains(xtraHtml, "<td style=\"text-align: right;\">TRUE</td>", "xtra_table logical value")
assertContains(xtraHtml, "<td style=\"text-align: right;\">Inf</td>", "xtra_table positive infinity")
assertContains(xtraHtml, "<td style=\"text-align: right;\">-Inf</td>", "xtra_table negative infinity")

## Current semantics: ordinary headings and row names use scoped th elements,
## and cell alignment uses CSS rather than obsolete HTML align attributes.
assertContains(xtraHtml, "<th scope=\"col\" style=\"text-align: left;\"></th>", "xtra_table empty corner heading")
assertContains(xtraHtml, "<th scope=\"row\" style=\"text-align: left;\">row", "xtra_table row names as row headers")
assertContains(xtraHtml, "scope=\"col\"", "xtra_table column-header scopes")
assertContains(xtraHtml, " style=\"text-align: ", "xtra_table CSS alignment present")
assertNotContains(xtraHtml, " align=\"", "xtra_table obsolete align attributes absent")

zeroRowHtml = xtra_table(data.frame(
  text = character(),
  value = numeric()
)) |>
  render_html() |>
  unclass()

zeroRowExpected = paste(
  c(
    "<table>",
    "  <thead>",
    "    <tr>",
    "      <th scope=\"col\" style=\"text-align: left;\"></th>",
    "      <th scope=\"col\" style=\"text-align: left;\">text</th>",
    "      <th scope=\"col\" style=\"text-align: right;\">value</th>",
    "    </tr>",
    "  </thead>",
    "  <tbody>",
    "  </tbody>",
    "</table>"
  ),
  collapse = "\n"
)

assertIdentical(zeroRowHtml, zeroRowExpected, "xtra_table zero-row output")

zeroColumnData = data.frame(row.names = c("first", "second"))
zeroColumnHtml = xtra_table(zeroColumnData) |>
  render_html() |>
  unclass()

zeroColumnExpected = paste(
  c(
    "<table>",
    "  <thead>",
    "    <tr>",
    "      <th scope=\"col\" style=\"text-align: left;\"></th>",
    "    </tr>",
    "  </thead>",
    "  <tbody>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">first</th>",
    "    </tr>",
    "    <tr>",
    "      <th scope=\"row\" style=\"text-align: left;\">second</th>",
    "    </tr>",
    "  </tbody>",
    "</table>"
  ),
  collapse = "\n"
)

assertIdentical(zeroColumnHtml, zeroColumnExpected, "xtra_table zero-column output")

structuredHtml = xtra_table(data.frame(A = 1:2, B = 3:4,
  row.names = c("first", "second"))) |>
  set_horizontal_rules(c(-1, 0, 1, 2), "booktabs") |>
  set_name_rotation(rowNames = TRUE, columnNames = TRUE) |>
  add_heading_row(c("", "Group <&>\"'"), c(1, 2), "before") |>
  render_html() |>
  unclass()

assertContains(
  structuredHtml,
  '<tr class="xtra-heading-row">',
  "xtra_table structured heading row"
)
assertContains(
  structuredHtml,
  '<th scope=\"colgroup\" colspan="2" style="text-align: center;">Group &lt;&amp;&gt;&quot;&#39;</th>',
  "xtra_table heading label and colspan"
)
assertContains(
  structuredHtml,
  '<th scope=\"col\" class="xtra-rotated" style="text-align: right;">A</th>',
  "xtra_table rotated column heading"
)
assertContains(
  structuredHtml,
  '<th scope=\"row\" class="xtra-rotated" style="text-align: left;">first</th>',
  "xtra_table rotated row name"
)
assertContains(
  structuredHtml,
  '<tr class="xtra-rule-after">',
  "xtra_table rule-position class"
)

cat("HTML context characterisation tests passed.\n")
