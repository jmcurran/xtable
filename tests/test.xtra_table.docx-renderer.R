library(xtable)

if (requireNamespace("flextable", quietly = TRUE) &&
    requireNamespace("xml2", quietly = TRUE)) {
  table = xtra_table(data.frame(
    value = c(1.24, NA_real_), type = c("A & B", "C"),
    row.names = c("First", "Second")
  )) |>
    set_column_labels(c("Estimate", "Group")) |>
    set_row_name_label("Observation") |>
    set_alignment(c("left", "right", "center")) |>
    format_digits(c(1, 0)) |>
    set_missing_value("Unavailable") |>
    add_heading_row(c("Item", "Results"), c(1, 2)) |>
    add_heading_row("Additional heading", 3, position = "after") |>
    set_horizontal_rules(c(-1, 0, 1, 2), style = "booktabs") |>
    set_name_rotation(columnNames = TRUE) |>
    set_caption("Caption <example>") |>
    add_table_note("Before the table", position = "above") |>
    add_table_note("After the table", marker = "*")

  output = render_docx(table, max_width = 3)
  stopifnot(inherits(output, "flextable"), sum(dim(output)$widths) <= 3.001)
  noHeadings = xtra_table(data.frame(value = 1:2)) |>
    omit_column_names()
  path = tempfile(fileext = ".docx")
  extracted = tempfile()
  flextable::save_as_docx(output, render_docx(noHeadings), path = path)
  bytes = unzip(path, "word/document.xml", exdir = extracted)
  document = xml2::read_xml(bytes)
  ns = xml2::xml_ns(document)
  tables = xml2::xml_find_all(document, ".//w:body/w:tbl", ns)
  rows = xml2::xml_find_all(tables[[1]], "./w:tr", ns)
  rowText = function(row) {
    xml2::xml_text(xml2::xml_find_all(row, ".//w:t", ns))
  }

  widths = xml2::xml_find_all(tables[[1]], "./w:tblGrid/w:gridCol", ns)
  stopifnot(
    length(tables) == 2L,
    length(widths) == 3L,
    sum(as.integer(xml2::xml_attr(widths, "w:w", ns))) <= 3L * 1440L + 2L,
    length(rows) == 6L,
    identical(rowText(rows[[1]]), c("Item", "Results")),
    identical(rowText(rows[[2]]), c("Observation", "Estimate", "Group")),
    identical(rowText(rows[[3]]), "Additional heading"),
    identical(rowText(rows[[4]]), c("First", "1.2", "A & B")),
    identical(rowText(rows[[5]]), c("Second", "Unavailable", "C")),
    identical(rowText(rows[[6]]), "* After the table"),
    length(xml2::xml_find_all(rows[[1]], ".//w:gridSpan[@w:val='2']", ns)) == 1L,
    length(xml2::xml_find_all(rows[[2]], ".//w:textDirection[@w:val='btLr']", ns)) == 2L,
    length(xml2::xml_find_all(tables[[1]], ".//w:tblHeader", ns)) == 3L,
    length(xml2::xml_find_all(tables[[2]], ".//w:tblHeader", ns)) == 0L
  )
  preceding = xml2::xml_find_first(tables[[1]], "preceding-sibling::w:p[1]", ns)
  stopifnot(identical(rowText(preceding), c("Caption <example>", "Before the table")))
  unlink(c(path, extracted), recursive = TRUE)
}
