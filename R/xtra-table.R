#' Construct an xtra table
#'
#' Creates an \code{xtra_table} object from a data frame. The object stores the
#' source data together with renderer-independent table state, formatting state,
#' and separate placeholders for LaTeX and HTML renderer configuration.
#'
#' This constructor is part of the parallel \code{xtra_table} API. It does not
#' alter or replace the existing \code{xtable()} constructor or
#' \code{print.xtable()} method.
#'
#' @param x A data frame containing the values to be represented as a table.
#'
#' @return An object of class \code{xtra_table}. The object contains the
#'   components \code{data}, \code{table}, \code{format}, and
#'   \code{renderers}. The source data are preserved without rendering or
#'   coercion.
#'
#' @details
#' The initial object has the following defaults:
#'
#' \itemize{
#'   \item no caption or label;
#'   \item row and column names included;
#'   \item no explicit alignment, digits, or display formats;
#'   \item an empty string for missing values; and
#'   \item empty LaTeX and HTML renderer settings.
#' }
#'
#' Matrices, model objects, and other rectangular objects are deliberately not
#' accepted by this first constructor. Support for additional source classes may
#' be added after the base object model has stabilised.
#'
#' @examples
#' data = data.frame(
#'   term = c("Intercept", "Slope"),
#'   estimate = c(1.25, 0.75)
#' )
#'
#' table = xtra_table(data)
#' class(table)
#' names(table)
#'
#' @export
xtra_table = function(x) {
  if (!is.data.frame(x)) {
    stop("x must be a data frame.", call. = FALSE)
  }

  structure(
    list(
      data = x,
      table = list(
        caption = NULL,
        label = NULL,
        includeRowNames = TRUE,
        includeColumnNames = TRUE
      ),
      format = list(
        alignment = NULL,
        digits = NULL,
        display = NULL,
        missingValue = ""
      ),
      renderers = list(
        latex = list(),
        html = list()
      )
    ),
    class = "xtra_table"
  )
}

#' Validate an xtra table object
#'
#' Checks the internal invariants currently established for an
#' \code{xtra_table} object. This helper is used by configuration verbs before
#' modifying table state.
#'
#' @param x An object to validate.
#'
#' @return \code{x}, invisibly, when the object is valid. Otherwise an error is
#'   raised.
#'
#' @keywords internal
.xtraValidateObject = function(x) {
  if (!inherits(x, "xtra_table")) {
    stop("x must be an xtra_table object.", call. = FALSE)
  }

  validNames = identical(
    names(x),
    c("data", "table", "format", "renderers")
  )

  validTable = is.list(x$table) &&
    identical(
      names(x$table),
      c("caption", "label", "includeRowNames", "includeColumnNames")
    ) &&
    (is.null(x$table$caption) ||
       (is.character(x$table$caption) &&
          length(x$table$caption) == 1L &&
          !is.na(x$table$caption))) &&
    (is.null(x$table$label) ||
       (is.character(x$table$label) &&
          length(x$table$label) == 1L &&
          !is.na(x$table$label))) &&
    is.logical(x$table$includeRowNames) &&
    length(x$table$includeRowNames) == 1L &&
    !is.na(x$table$includeRowNames) &&
    is.logical(x$table$includeColumnNames) &&
    length(x$table$includeColumnNames) == 1L &&
    !is.na(x$table$includeColumnNames)

  validFormat = is.list(x$format) &&
    identical(
      names(x$format),
      c("alignment", "digits", "display", "missingValue")
    ) &&
    (is.null(x$format$alignment) ||
       (is.character(x$format$alignment) &&
          length(x$format$alignment) == ncol(x$data) &&
          !anyNA(x$format$alignment) &&
          all(x$format$alignment %in% c("left", "center", "right")))) &&
    (is.null(x$format$digits) ||
       (is.integer(x$format$digits) &&
          length(x$format$digits) == ncol(x$data) &&
          !anyNA(x$format$digits) &&
          all(x$format$digits >= 0))) &&
    (is.null(x$format$display) ||
       (is.character(x$format$display) &&
          length(x$format$display) == ncol(x$data) &&
          !anyNA(x$format$display) &&
          all(x$format$display %in%
                c("string", "integer", "fixed", "exponential", "general")))) &&
    is.character(x$format$missingValue) &&
    length(x$format$missingValue) == 1L &&
    !is.na(x$format$missingValue)

  validRenderers = is.list(x$renderers) &&
    identical(names(x$renderers), c("latex", "html")) &&
    is.list(x$renderers$latex) &&
    is.list(x$renderers$html)

  if (!is.data.frame(x$data) || !validNames || !validTable ||
      !validFormat || !validRenderers) {
    stop("x is not a valid xtra_table object.", call. = FALSE)
  }

  ## Return
  invisible(x)
}

#' Set an xtra table caption
#'
#' Sets renderer-independent caption metadata on an \code{xtra_table} object.
#' The caption is stored as table state and is not rendered by this function.
#'
#' @param x An \code{xtra_table} object.
#' @param caption A single non-missing character value, or \code{NULL} to
#'   remove the caption.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' data = data.frame(term = c("Intercept", "Slope"))
#'
#' table = xtra_table(data) |>
#'   set_caption("Regression results")
#'
#' table$table$caption
#'
#' @export
set_caption = function(x, caption) {
  .xtraValidateObject(x)

  if (!is.null(caption) &&
      (!is.character(caption) || length(caption) != 1L || is.na(caption))) {
    stop(
      "caption must be NULL or a non-missing character value.",
      call. = FALSE
    )
  }

  x$table["caption"] = list(caption)

  ## Return
  x
}

#' Set an xtra table label
#'
#' Sets renderer-independent label metadata on an \code{xtra_table} object.
#' The label is stored as table state and is not interpreted as LaTeX, HTML, or
#' another renderer-specific identifier by this function.
#'
#' @param x An \code{xtra_table} object.
#' @param label A single non-missing character value, or \code{NULL} to remove
#'   the label.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' data = data.frame(term = c("Intercept", "Slope"))
#'
#' table = xtra_table(data) |>
#'   set_label("regression-results")
#'
#' table$table$label
#'
#' @export
set_label = function(x, label) {
  .xtraValidateObject(x)

  if (!is.null(label) &&
      (!is.character(label) || length(label) != 1L || is.na(label))) {
    stop(
      "label must be NULL or a non-missing character value.",
      call. = FALSE
    )
  }

  x$table["label"] = list(label)

  ## Return
  x
}

#' Include or omit xtra table row names
#'
#' Controls whether row names are included when an \code{xtra_table} object is
#' rendered. The setting is renderer-independent and is honoured by both the
#' LaTeX and HTML renderers.
#'
#' @param x An \code{xtra_table} object.
#' @param include A single non-missing logical value. \code{TRUE} includes row
#'   names and \code{FALSE} omits them.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @details
#' \code{omit_row_names(x)} is a convenience wrapper equivalent to
#' \code{include_row_names(x, FALSE)}.
#'
#' @examples
#' data = data.frame(value = c(1.25, 0.75), row.names = c("A", "B"))
#'
#' table = xtra_table(data) |>
#'   include_row_names(FALSE)
#'
#' table$table$includeRowNames
#'
#' table = table |>
#'   include_row_names()
#'
#' table$table$includeRowNames
#'
#' @export
include_row_names = function(x, include = TRUE) {
  .xtraValidateObject(x)

  if (!is.logical(include) || length(include) != 1L || is.na(include)) {
    stop("include must be a single non-missing logical value.", call. = FALSE)
  }

  x$table$includeRowNames = include

  ## Return
  x
}

#' @rdname include_row_names
#' @export
omit_row_names = function(x) {
  ## Return
  include_row_names(x, FALSE)
}

#' Include or omit xtra table column names
#'
#' Controls whether column names are included when an \code{xtra_table} object
#' is rendered. The setting is renderer-independent and is honoured by both the
#' LaTeX and HTML renderers.
#'
#' @param x An \code{xtra_table} object.
#' @param include A single non-missing logical value. \code{TRUE} includes
#'   column names and \code{FALSE} omits them.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @details
#' \code{include_col_names()} is a shorter alias for
#' \code{include_column_names()}. \code{omit_column_names(x)} and
#' \code{omit_col_names(x)} are convenience forms equivalent to
#' \code{include_column_names(x, FALSE)}.
#'
#' @examples
#' data = data.frame(term = c("Intercept", "Slope"))
#'
#' table = xtra_table(data) |>
#'   include_col_names(FALSE)
#'
#' table$table$includeColumnNames
#'
#' table = table |>
#'   include_column_names()
#'
#' table$table$includeColumnNames
#'
#' @export
include_column_names = function(x, include = TRUE) {
  .xtraValidateObject(x)

  if (!is.logical(include) || length(include) != 1L || is.na(include)) {
    stop("include must be a single non-missing logical value.", call. = FALSE)
  }

  x$table$includeColumnNames = include

  ## Return
  x
}

#' @rdname include_column_names
#' @export
include_col_names = include_column_names

#' @rdname include_column_names
#' @export
omit_column_names = function(x) {
  ## Return
  include_column_names(x, FALSE)
}

#' @rdname include_column_names
#' @export
omit_col_names = omit_column_names

#' Set xtra table column alignment
#'
#' Sets renderer-independent alignment instructions for the data columns of an
#' \code{xtra_table} object. Alignment values are stored as logical table
#' formatting state and are not rendered by this function.
#'
#' @param x An \code{xtra_table} object.
#' @param alignment \code{NULL}, or a character vector containing one value per
#'   data column. Permitted values are \code{"left"}, \code{"center"}, and
#'   \code{"right"}. A single value is recycled across all data columns.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' data = data.frame(term = c("Intercept", "Slope"), estimate = c(1.25, 0.75))
#'
#' table = xtra_table(data) |>
#'   set_alignment(c("left", "right"))
#'
#' table$format$alignment
#'
#' @export
set_alignment = function(x, alignment) {
  .xtraValidateObject(x)

  if (!is.null(alignment)) {
    if (!is.character(alignment) || anyNA(alignment) ||
        !(length(alignment) %in% c(1L, ncol(x$data))) ||
        !all(alignment %in% c("left", "center", "right"))) {
      stop(
        paste0(
          "alignment must be NULL or a character vector of length one or ",
          "the number of data columns, containing only left, center, or right."
        ),
        call. = FALSE
      )
    }

    alignment = rep(alignment, length.out = ncol(x$data))
  }

  x$format["alignment"] = list(alignment)

  ## Return
  x
}

#' Set xtra table digits
#'
#' Sets renderer-independent digit instructions for the data columns of an
#' \code{xtra_table} object. Digit values are stored as formatting state and are
#' not applied by this function.
#'
#' @param x An \code{xtra_table} object.
#' @param digits \code{NULL}, or a non-negative integer vector containing one
#'   value per data column. A single value is recycled across all data columns.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' data = data.frame(term = c("Intercept", "Slope"), estimate = c(1.25, 0.75))
#'
#' table = xtra_table(data) |>
#'   format_digits(c(0, 2))
#'
#' table$format$digits
#'
#' @export
format_digits = function(x, digits) {
  .xtraValidateObject(x)

  if (!is.null(digits)) {
    validDigits = is.numeric(digits) &&
      !anyNA(digits) &&
      length(digits) %in% c(1L, ncol(x$data)) &&
      all(is.finite(digits)) &&
      all(digits >= 0) &&
      all(digits == as.integer(digits))

    if (!validDigits) {
      stop(
        paste0(
          "digits must be NULL or a non-negative integer vector of length ",
          "one or the number of data columns."
        ),
        call. = FALSE
      )
    }

    digits = rep(as.integer(digits), length.out = ncol(x$data))
  }

  x$format["digits"] = list(digits)

  ## Return
  x
}

#' Set xtra table display formats
#'
#' Sets renderer-independent display-format instructions for the data columns
#' of an \code{xtra_table} object. Display formats are stored as formatting
#' state and are not applied by this function.
#'
#' @param x An \code{xtra_table} object.
#' @param display \code{NULL}, or a character vector containing one value per
#'   data column. Permitted values are \code{"string"}, \code{"integer"},
#'   \code{"fixed"}, \code{"exponential"}, and \code{"general"}. A single
#'   value is recycled across all data columns.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' data = data.frame(term = c("Intercept", "Slope"), estimate = c(1.25, 0.75))
#'
#' table = xtra_table(data) |>
#'   set_display(c("string", "fixed"))
#'
#' table$format$display
#'
#' @export
set_display = function(x, display) {
  .xtraValidateObject(x)

  allowedDisplay = c("string", "integer", "fixed", "exponential", "general")

  if (!is.null(display)) {
    if (!is.character(display) || anyNA(display) ||
        !(length(display) %in% c(1L, ncol(x$data))) ||
        !all(display %in% allowedDisplay)) {
      stop(
        paste0(
          "display must be NULL or a character vector of length one or the ",
          "number of data columns, containing only string, integer, fixed, ",
          "exponential, or general."
        ),
        call. = FALSE
      )
    }

    display = rep(display, length.out = ncol(x$data))
  }

  x$format["display"] = list(display)

  ## Return
  x
}

#' Set the xtra table missing-value representation
#'
#' Sets the renderer-independent character value used to represent missing data
#' in an \code{xtra_table} object. The value is stored as formatting state and is
#' not rendered by this function.
#'
#' @param x An \code{xtra_table} object.
#' @param missingValue A single non-missing character value.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' data = data.frame(value = c(1, NA))
#'
#' table = xtra_table(data) |>
#'   set_missing_value("NA")
#'
#' table$format$missingValue
#'
#' @export
set_missing_value = function(x, missingValue) {
  .xtraValidateObject(x)

  if (!is.character(missingValue) || length(missingValue) != 1L ||
      is.na(missingValue)) {
    stop(
      "missingValue must be a non-missing character value.",
      call. = FALSE
    )
  }

  x$format$missingValue = missingValue

  ## Return
  x
}


#' Render an xtra table as LaTeX
#'
#' Renders a validated \code{xtra_table} object as a deterministic LaTeX table
#' fragment. Rendering is side-effect free: the result is returned as a single
#' character value and is neither printed nor written to a file.
#'
#' @param x An \code{xtra_table} object.
#'
#' @return A single character value containing the rendered LaTeX table.
#'
#' @details
#' The initial renderer supports the current renderer-independent table and
#' formatting state. It includes row and column names according to the logical
#' table state, applies alignment, digits, display, and missing-value settings,
#' and emits caption and label metadata when present.
#'
#' Renderer-specific LaTeX settings are not yet supported. A non-empty
#' \code{x$renderers$latex} component causes an error rather than being silently
#' ignored. Text values are escaped for ordinary LaTeX table use.
#'
#' @examples
#' data = data.frame(
#'   term = c("Intercept", "Slope"),
#'   estimate = c(1.25, 0.75)
#' )
#'
#' latex = xtra_table(data) |>
#'   set_caption("Regression results") |>
#'   render_latex()
#'
#' cat(latex)
#'
#' @export
render_latex = function(x) {
  .xtraValidateObject(x)

  if (length(x$renderers$latex) != 0L) {
    stop(
      "Renderer-specific LaTeX settings are not supported yet.",
      call. = FALSE
    )
  }

  alignment = .xtraResolveLatexAlignment(x)
  cells = .xtraFormatLatexCells(x)
  lines = c(
    "\\begin{table}",
    "\\centering",
    paste0("\\begin{tabular}{", paste0(alignment, collapse = ""), "}"),
    "  \\hline"
  )

  if (x$table$includeColumnNames) {
    headings = colnames(x$data)
    if (x$table$includeRowNames) {
      headings = c("", headings)
    }
    lines = c(
      lines,
      paste0("  ", paste(.xtraEscapeLatex(headings), collapse = " & "), " \\\\"),
      "  \\hline"
    )
  }

  if (nrow(x$data) > 0L) {
    for (i in seq_len(nrow(x$data))) {
      row = cells[i, , drop = TRUE]
      if (x$table$includeRowNames) {
        row = c(.xtraEscapeLatex(rownames(x$data)[i]), row)
      }
      lines = c(lines, paste0("  ", paste(row, collapse = " & "), " \\\\"))
    }
  }

  lines = c(lines, "  \\hline", "\\end{tabular}")

  if (!is.null(x$table$caption)) {
    lines = c(lines, paste0("\\caption{", .xtraEscapeLatex(x$table$caption), "}"))
  }
  if (!is.null(x$table$label)) {
    lines = c(lines, paste0("\\label{", .xtraEscapeLatex(x$table$label), "}"))
  }

  lines = c(lines, "\\end{table}")

  ## Return
  paste(lines, collapse = "\n")
}

#' Resolve LaTeX alignment for an xtra table
#'
#' Maps renderer-independent alignment state to a complete LaTeX tabular
#' alignment vector, including the optional row-name column.
#'
#' @param x A validated \code{xtra_table} object.
#'
#' @return A character vector of LaTeX alignment codes.
#'
#' @keywords internal
.xtraResolveLatexAlignment = function(x) {
  alignment = x$format$alignment

  if (is.null(alignment)) {
    alignment = vapply(
      x$data,
      function(column) {
        if (is.numeric(column) || is.logical(column)) {
          "right"
        } else {
          "left"
        }
      },
      character(1)
    )
  }

  alignment = c(left = "l", center = "c", right = "r")[alignment]
  unname(alignment) -> alignment

  if (x$table$includeRowNames) {
    alignment = c("l", alignment)
  }

  ## Return
  alignment
}

#' Format xtra table cells for LaTeX
#'
#' Applies renderer-independent display, digits, and missing-value state, then
#' escapes the resulting values for ordinary LaTeX table use.
#'
#' @param x A validated \code{xtra_table} object.
#'
#' @return A character matrix with one row and column per source-data cell.
#'
#' @keywords internal
.xtraFormatLatexCells = function(x) {
  result = matrix("", nrow = nrow(x$data), ncol = ncol(x$data))

  for (j in seq_len(ncol(x$data))) {
    column = x$data[[j]]
    display = if (is.null(x$format$display)) {
      if (is.integer(column)) {
        "integer"
      } else if (is.numeric(column)) {
        "fixed"
      } else {
        "string"
      }
    } else {
      x$format$display[j]
    }
    digits = if (is.null(x$format$digits)) 2L else x$format$digits[j]

    formatted = vapply(
      seq_along(column),
      function(i) {
        if (is.na(column[i])) {
          x$format$missingValue
        } else {
          .xtraFormatLatexValue(column[i], display, digits)
        }
      },
      character(1)
    )

    result[, j] = .xtraEscapeLatex(formatted)
  }

  ## Return
  result
}

#' Format one xtra table value for LaTeX
#'
#' @param value A single non-missing source value.
#' @param display A validated renderer-independent display category.
#' @param digits A validated non-negative integer.
#'
#' @return A single unescaped character value.
#'
#' @keywords internal
.xtraFormatLatexValue = function(value, display, digits) {
  if (display == "string") {
    result = as.character(value)
  } else if (display == "integer") {
    result = formatC(as.numeric(value), format = "d")
  } else if (display == "fixed") {
    result = formatC(as.numeric(value), format = "f", digits = digits)
  } else if (display == "exponential") {
    result = formatC(as.numeric(value), format = "e", digits = digits)
  } else {
    result = formatC(as.numeric(value), format = "g", digits = digits)
  }

  ## Return
  result
}

#' Escape text for the initial xtra table LaTeX renderer
#'
#' @param x A character vector.
#'
#' @return A character vector with ordinary LaTeX special characters escaped.
#'
#' @keywords internal
.xtraEscapeLatex = function(x) {
  escapeOne = function(value) {
    characters = strsplit(as.character(value), "", fixed = TRUE)[[1]]
    replacements = c(
      "\\" = "\\textbackslash{}",
      "{" = "\\{",
      "}" = "\\}",
      "&" = "\\&",
      "%" = "\\%",
      "$" = "\\$",
      "#" = "\\#",
      "_" = "\\_",
      "^" = "\\textasciicircum{}",
      "~" = "\\textasciitilde{}"
    )
    matched = characters %in% names(replacements)
    characters[matched] = replacements[characters[matched]]

    ## Return
    paste0(characters, collapse = "")
  }

  result = vapply(x, escapeOne, character(1), USE.NAMES = FALSE)

  ## Return
  result
}

#' Render an xtra table as HTML
#'
#' Renders a validated \code{xtra_table} object as a deterministic HTML table
#' fragment. Rendering is side-effect free: the result is returned and is
#' neither printed nor written to a file.
#'
#' @param x An \code{xtra_table} object.
#'
#' @return A single character value containing the rendered HTML table.
#'
#' @details
#' The initial renderer supports the current renderer-independent table and
#' formatting state. It includes row and column names according to the logical
#' table state, applies alignment, digits, display, and missing-value settings,
#' and emits caption and label metadata when present.
#'
#' Renderer-specific HTML settings are not yet supported. A non-empty
#' \code{x$renderers$html} component causes an error rather than being silently
#' ignored. Text and attribute values are escaped for ordinary HTML table use.
#'
#' @examples
#' data = data.frame(
#'   term = c("Intercept", "Slope"),
#'   estimate = c(1.25, 0.75)
#' )
#'
#' html = xtra_table(data) |>
#'   set_caption("Regression results") |>
#'   render_html()
#'
#' cat(html)
#'
#' @export
render_html = function(x) {
  .xtraValidateObject(x)

  if (length(x$renderers$html) != 0L) {
    stop(
      "Renderer-specific HTML settings are not supported yet.",
      call. = FALSE
    )
  }

  alignment = .xtraResolveHtmlAlignment(x)
  cells = .xtraFormatHtmlCells(x)
  tableTag = if (is.null(x$table$label)) {
    "<table>"
  } else {
    paste0("<table id=\"", .xtraEscapeHtml(x$table$label), "\">")
  }
  lines = tableTag

  if (!is.null(x$table$caption)) {
    lines = c(
      lines,
      paste0("  <caption>", .xtraEscapeHtml(x$table$caption), "</caption>")
    )
  }

  if (x$table$includeColumnNames) {
    headings = colnames(x$data)
    if (x$table$includeRowNames) {
      headings = c("", headings)
    }
    lines = c(lines, "  <thead>", "    <tr>")
    for (heading in headings) {
      lines = c(
        lines,
        paste0("      <th>", .xtraEscapeHtml(heading), "</th>")
      )
    }
    lines = c(lines, "    </tr>", "  </thead>")
  }

  lines = c(lines, "  <tbody>")
  if (nrow(x$data) > 0L) {
    for (i in seq_len(nrow(x$data))) {
      row = cells[i, , drop = TRUE]
      rowAlignment = alignment
      if (x$table$includeRowNames) {
        row = c(.xtraEscapeHtml(rownames(x$data)[i]), row)
      }

      lines = c(lines, "    <tr>")
      for (j in seq_along(row)) {
        lines = c(
          lines,
          paste0(
            "      <td align=\"", rowAlignment[j], "\">",
            row[j],
            "</td>"
          )
        )
      }
      lines = c(lines, "    </tr>")
    }
  }
  lines = c(lines, "  </tbody>", "</table>")

  ## Return
  paste(lines, collapse = "\n")
}

#' Resolve HTML alignment for an xtra table
#'
#' Resolves renderer-independent alignment state to a complete HTML alignment
#' vector, including the optional row-name column.
#'
#' @param x A validated \code{xtra_table} object.
#'
#' @return A character vector of HTML alignment values.
#'
#' @keywords internal
.xtraResolveHtmlAlignment = function(x) {
  alignment = x$format$alignment

  if (is.null(alignment)) {
    alignment = vapply(
      x$data,
      function(column) {
        if (is.numeric(column) || is.logical(column)) {
          "right"
        } else {
          "left"
        }
      },
      character(1)
    )
  }

  if (x$table$includeRowNames) {
    alignment = c("left", alignment)
  }

  ## Return
  unname(alignment)
}

#' Format xtra table cells for HTML
#'
#' Applies renderer-independent display, digits, and missing-value state, then
#' escapes the resulting values for ordinary HTML table use.
#'
#' @param x A validated \code{xtra_table} object.
#'
#' @return A character matrix with one row and column per source-data cell.
#'
#' @keywords internal
.xtraFormatHtmlCells = function(x) {
  result = matrix("", nrow = nrow(x$data), ncol = ncol(x$data))

  for (j in seq_len(ncol(x$data))) {
    column = x$data[[j]]
    display = if (is.null(x$format$display)) {
      if (is.integer(column)) {
        "integer"
      } else if (is.numeric(column)) {
        "fixed"
      } else {
        "string"
      }
    } else {
      x$format$display[j]
    }
    digits = if (is.null(x$format$digits)) 2L else x$format$digits[j]

    formatted = vapply(
      seq_along(column),
      function(i) {
        if (is.na(column[i])) {
          x$format$missingValue
        } else {
          .xtraFormatHtmlValue(column[i], display, digits)
        }
      },
      character(1)
    )

    result[, j] = .xtraEscapeHtml(formatted)
  }

  ## Return
  result
}

#' Format one xtra table value for HTML
#'
#' @param value A single non-missing source value.
#' @param display A validated renderer-independent display category.
#' @param digits A validated non-negative integer.
#'
#' @return A single unescaped character value.
#'
#' @keywords internal
.xtraFormatHtmlValue = function(value, display, digits) {
  if (display == "string") {
    result = as.character(value)
  } else if (display == "integer") {
    result = formatC(as.numeric(value), format = "d")
  } else if (display == "fixed") {
    result = formatC(as.numeric(value), format = "f", digits = digits)
  } else if (display == "exponential") {
    result = formatC(as.numeric(value), format = "e", digits = digits)
  } else {
    result = formatC(as.numeric(value), format = "g", digits = digits)
  }

  ## Return
  result
}

#' Escape text for the initial xtra table HTML renderer
#'
#' @param x A character vector.
#'
#' @return A character vector with ordinary HTML special characters escaped.
#'
#' @keywords internal
.xtraEscapeHtml = function(x) {
  escapeOne = function(value) {
    value = gsub("&", "&amp;", as.character(value), fixed = TRUE)
    value = gsub("<", "&lt;", value, fixed = TRUE)
    value = gsub(">", "&gt;", value, fixed = TRUE)
    value = gsub("\"", "&quot;", value, fixed = TRUE)
    value = gsub("'", "&#39;", value, fixed = TRUE)

    ## Return
    value
  }

  result = vapply(x, escapeOne, character(1), USE.NAMES = FALSE)

  ## Return
  result
}
