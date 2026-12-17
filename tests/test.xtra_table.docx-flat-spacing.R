library(xtable)

if (requireNamespace("flextable", quietly = TRUE) &&
    requireNamespace("xml2", quietly = TRUE)) local({
  cars = mtcars
  cars$cyl = factor(cars$cyl, levels = c(4, 6, 8),
    labels = c("four", "six", "eight"))
  flat = ftable(cars$cyl, cars$vs, cars$am, cars$gear,
    row.vars = c(2, 4),
    dnn = c("Cylinders", "V/S", "Transmission", "Gears"))
  for (method in c("non.compact", "row.compact", "col.compact", "compact")) {
    source = format(flat, quote = FALSE, method = method)
    table = xtra_table(flat, ftableMethod = method, ftableSeparator = " | ")
    path = tempfile(fileext = ".docx")
    extracted = tempfile()
    flextable::save_as_docx(render_docx(table), render_docx(table, max_width = 2), path = path)
    document = xml2::read_xml(unzip(path, "word/document.xml", exdir = extracted))
    ns = xml2::xml_ns(document)
    tables = xml2::xml_find_all(document, ".//w:body/w:tbl", ns)
    stopifnot(length(tables) == 2L)
    widths = function(table) as.integer(xml2::xml_attr(
      xml2::xml_find_all(table, "./w:tblGrid/w:gridCol", ns), "w:w", ns))
    normal = widths(tables[[1L]])
    narrow = widths(tables[[2L]])
    stopifnot(length(normal) == ncol(source),
      sum(normal) <= 6.5 * 1440 + ncol(source),
      all(narrow > 0L), sum(narrow) <= 2 * 1440 + ncol(source))
    rows = xml2::xml_find_all(tables[[1L]], "./w:tr", ns)
    stopifnot(length(rows) == nrow(source))
    countColumns = seq.int(ncol(source) - ncol(flat) + 1L, ncol(source))
    actual = t(vapply(rows, function(row) {
      cells = xml2::xml_find_all(row, "./w:tc", ns)
      # Every contingency-count column must have the same right alignment.
      countAlignment = vapply(cells[countColumns], function(cell)
        xml2::xml_attr(xml2::xml_find_first(cell, ".//w:jc", ns), "w:val", ns), character(1))
      stopifnot(all(countAlignment == "right"))
      vapply(cells, function(cell) paste(xml2::xml_text(
        xml2::xml_find_all(cell, ".//w:t", ns)), collapse = ""), character(1))
    }, character(ncol(source))))
    stopifnot(identical(unname(matrix(trimws(actual), nrow(actual))),
      unname(matrix(trimws(source), nrow(source)))))
    unlink(c(path, extracted), recursive = TRUE)
  }
})
