#' Render an xtra table for Word
#'
#' Converts an xtra table to an editable Word table. The returned object can be
#' used in a Word R Markdown document, saved with
#' \code{flextable::save_as_docx()}, or added to an existing document with
#' \code{flextable::body_add_flextable()}.
#'
#' @param x An \code{xtra_table} object.
#' @param max_width Maximum table width in inches. The default fits US Letter
#'   pages with one-inch margins.
#' @return A \code{flextable} object.
#' @details The renderer uses the shared cell formatting, alignment, and labels.
#'   It supports grouped headings, horizontal rules, captions, table notes,
#'   and name rotation. The heading region repeats across Word pages.
#'   Labels and cell values are rendered as ordinary text.
#' @examples
#' if (requireNamespace("flextable", quietly = TRUE)) {
#'   table = xtra_table(head(mtcars)) |>
#'     set_caption("Fuel economy of six cars") |>
#'     set_row_name_label("Model")
#'   word_table = render_docx(table)
#' }
#' @export
render_docx = function(x, max_width = 6.5) {
  .xtraValidateObject(x)
  if (!is.numeric(max_width) || length(max_width) != 1L ||
      !is.finite(max_width) || max_width <= 0) {
    stop("max_width must be a single positive finite number.", call. = FALSE)
  }
  if (!requireNamespace("flextable", quietly = TRUE)) {
    stop("Install the flextable package to render tables for Word.", call. = FALSE)
  }
  if (utils::packageVersion("flextable") < "0.10.1") {
    stop("flextable 0.10.1 or newer is required to render tables for Word.", call. = FALSE)
  }

  cells = .xtraFormatCells(x)
  labels = .xtraResolveColumnLabels(x)
  if (x$table$includeRowNames) {
    cells = cbind(rownames(x$data), cells)
    rowNameLabel = if (is.null(x$table$rowNameLabel)) "" else x$table$rowNameLabel
    labels = c(rowNameLabel, labels)
  }

  headings = x$table$headingRows
  hasHeader = x$table$includeColumnNames || length(headings) > 0L
  if (ncol(cells) == 0L || (nrow(cells) == 0L && !hasHeader)) {
    stop("A Word table needs at least one displayed column and row.", call. = FALSE)
  }
  data = as.data.frame(cells, stringsAsFactors = FALSE)
  names(data) = paste0("column", seq_len(ncol(data)))
  table = flextable::flextable(data, theme_fun = NULL)
  alignment = .xtraResolveAlignment(x)
  table = flextable::align(table, align = alignment, part = "body")

  if (x$table$includeColumnNames) {
    table = flextable::set_header_labels(table, values = labels)
  } else {
    table = flextable::delete_part(table, part = "header")
  }
  before = vapply(headings, function(row) row$position == "before", logical(1))
  for (row in rev(headings[before])) {
    table = flextable::add_header_row(table, top = TRUE,
      values = row$labels, colwidths = row$spans)
  }
  for (row in headings[!before]) {
    table = flextable::add_header_row(table, top = FALSE,
      values = row$labels, colwidths = row$spans)
  }
  if (hasHeader) {
    table = flextable::bold(table, part = "header")
    table = flextable::align(table, align = "center", part = "header")
  }
  if (x$table$includeColumnNames) {
    ordinaryHeader = sum(before) + 1L
    table = flextable::align(table, i = ordinaryHeader, align = alignment,
      part = "header")
    if (x$table$rotateColumnNames) {
      columns = seq_len(ncol(x$data)) + as.integer(x$table$includeRowNames)
      if (length(columns) > 0L) {
        table = flextable::rotate(table, i = ordinaryHeader, j = columns,
          rotation = "btlr", part = "header")
      }
    }
  }
  if (x$table$includeRowNames && x$table$rotateRowNames) {
    table = flextable::rotate(table, j = 1L, rotation = "btlr", part = "body")
  }

  table = .xtraDocxRules(table, x$table$rules, nrow(cells), hasHeader)

  notes = x$table$notes
  above = vapply(notes, function(note) note$position == "above", logical(1))
  noteText = vapply(notes, function(note) {
    if (is.null(note$marker)) note$text else paste(note$marker, note$text)
  }, character(1))
  caption = c(x$table$caption, noteText[above])
  if (length(caption) > 0L) {
    caption = flextable::as_paragraph(paste(caption, collapse = "\n"))
    table = flextable::set_caption(table, caption = caption)
  }
  if (any(!above)) {
    table = flextable::add_footer_lines(table, values = noteText[!above])
    table = flextable::align(table, align = "left", part = "footer")
  }
  widths = flextable::dim_pretty(table, part = c("header", "body"))$widths
  widths = widths + 0.1
  table = flextable::width(table, width = widths * min(1, max_width / sum(widths)))
  table = flextable::set_table_properties(table, layout = "fixed",
    opts_word = list(repeat_headers = TRUE, split = FALSE))
  flextable::paginate(table, init = FALSE, hdr_ftr = TRUE)
}

.xtraDocxRules = function(table, rules, rowCount, hasHeader) {
  table = flextable::border_remove(table)
  width = if (rules$style == "booktabs") 1 else 0.5
  outer = officer::fp_border(color = "#898989", width = width)
  inner = officer::fp_border(color = "#898989", width = 0.5)

  if (-1L %in% rules$positions) {
    part = if (hasHeader) "header" else "body"
    table = flextable::hline_top(table, border = outer, part = part)
  }
  if (hasHeader && 0L %in% rules$positions) {
    table = flextable::hline_bottom(table, border = inner, part = "header")
  }
  body = rules$positions[rules$positions > 0L & rules$positions < rowCount]
  if (length(body) > 0L) {
    table = flextable::hline(table, i = body, border = inner, part = "body")
  }
  if (rowCount > 0L && rowCount %in% rules$positions) {
    table = flextable::hline_bottom(table, border = outer, part = "body")
  }
  table
}
