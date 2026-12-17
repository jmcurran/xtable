#' Construct an xtra table
#'
#' Creates an \code{xtra_table} object from a supported rectangular or
#' statistical source. Rectangular sources and selected model objects are
#' converted to the canonical data-frame representation used by the renderers.
#'
#' This constructor is part of the parallel \code{xtra_table} API. It does not
#' alter or replace the existing \code{xtable()} constructor or
#' \code{print.xtable()} method.
#'
#' @param x A supported rectangular source, flat table, or statistical object.
#'   Supported statistical classes are \code{anova}, \code{aov}, \code{summary.aov},
#'   \code{aovlist}, \code{summary.aovlist}, \code{lm}, \code{summary.lm},
#'   \code{glm}, \code{summary.glm}, \code{prcomp}, and
#'   \code{summary.prcomp}, plus \code{coxph}. \code{zoo} series preserve
#'   their original index. Existing \code{xtable} objects are converted with
#'   \code{as.xtra_table()}.
#' @param ftableMethod Layout method used when \code{x} is an \code{ftable}.
#' @param ftableSeparator Separator used by compact flat-table layouts.
#'
#' @return An object of class \code{xtra_table}. The object contains the
#'   components \code{data}, \code{table}, \code{format}, and
#'   \code{renderers}. The \code{data} component is the canonical data-frame
#'   representation of the supplied source.
#'
#' @details
#' Data frames are preserved directly. Matrices preserve their row and column
#' names while being converted with \code{check.names = FALSE}. One- and
#' two-dimensional tables preserve their displayed row and column labels.
#' Time-series objects use the same rectangular layout rules as the established
#' \code{xtable.ts()} method, including period labels and padding incomplete
#' univariate periods with missing values.
#' Zoo series instead keep one row per observation, with the original index
#' as row names and no inserted periods. Cox models provide coefficient,
#' hazard-ratio, standard-error, z-statistic, and p-value columns.
#'
#' The initial object has the following defaults:
#'
#' \itemize{
#'   \item no caption, label, or table notes;
#'   \item row and column names included;
#'   \item no explicit alignment, digits, or display formats;
#'   \item an empty string for missing values; and
#'   \item empty LaTeX and HTML renderer settings.
#' }
#'
#' Arrays without a supported rectangular adapter and tables of more than two
#' dimensions remain outside this constructor. Flat tables are converted through
#' the base \code{format.ftable()} layout and preserve compact-layout choices.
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
#' matrixTable = xtra_table(matrix(1:4, nrow = 2))
#' matrixTable$data
#'
#' @export
xtra_table = function(
    x,
    ftableMethod = c("non.compact", "row.compact", "col.compact", "compact"),
    ftableSeparator = " $\\vert$ ") {
  if (inherits(x, "xtable")) return(as.xtra_table(x))
  ftableMethod = match.arg(ftableMethod)
  specification = .xtraSourceSpecification(x, ftableMethod, ftableSeparator)

  table = structure(
    list(
      data = specification$data,
      table = list(
        caption = NULL,
        label = NULL,
        includeRowNames = specification$table$includeRowNames,
        includeColumnNames = specification$table$includeColumnNames,
        columnLabels = NULL,
        rowNameLabel = NULL,
        rules = specification$table$rules,
        rotateRowNames = FALSE,
        rotateColumnNames = FALSE,
        headingRows = specification$table$headingRows,
        notes = list()
      ),
      format = list(
        alignment = specification$alignment,
        digits = specification$digits,
        display = specification$display,
        missingValue = ""
      ),
      renderers = list(
        latex = list(),
        html = list()
      )
    ),
    class = "xtra_table"
  )

  if (length(specification$mathematicalColumnNames) > 0L) {
    attr(table, "mathematicalColumnNames") = specification$mathematicalColumnNames
  }

  ## Return
  table
}

#' Convert a supported source to an xtra table specification
#'
#' Dispatches supported statistical classes before rectangular classes and
#' returns the canonical data plus any established default formatting needed by
#' that source class.
#'
#' @param x A prospective source object.
#'
#' @return A list containing \code{data}, \code{alignment}, \code{digits}, and
#'   \code{display}.
#'
#' @keywords internal
.xtraSourceSpecification = function(
    x, ftableMethod = "non.compact", ftableSeparator = " $\\vert$ ") {
  if (inherits(x, "zoo")) {
    specification = .xtraZooSpecification(x)
  } else if (inherits(x, "coxph")) {
    specification = .xtraCoxphSpecification(x)
  } else if (inherits(x, "ftable")) {
    specification = .xtraFtableSpecification(x, ftableMethod, ftableSeparator)
  } else if (inherits(x, "summary.aovlist")) {
    specification = .xtraAovListSpecification(x)
  } else if (inherits(x, "aovlist")) {
    specification = .xtraAovListSpecification(summary(x))
  } else if (inherits(x, "summary.aov")) {
    specification = .xtraAnovaSpecification(x[[1]])
  } else if (inherits(x, "aov")) {
    specification = .xtraAnovaSpecification(anova(x))
  } else if (inherits(x, "anova")) {
    specification = .xtraAnovaSpecification(x)
  } else if (inherits(x, "summary.glm") || inherits(x, "summary.lm")) {
    specification = .xtraCoefficientSpecification(x)
  } else if (inherits(x, "glm") || inherits(x, "lm")) {
    specification = .xtraCoefficientSpecification(summary(x))
  } else if (inherits(x, "summary.prcomp")) {
    specification = .xtraPrcompSpecification(x$importance)
  } else if (inherits(x, "prcomp")) {
    specification = .xtraPrcompSpecification(x$rotation)
  } else {
    specification = list(
      data = .xtraRectangularData(x),
      alignment = NULL,
      digits = NULL,
      display = NULL,
      table = NULL,
      mathematicalColumnNames = integer()
    )
  }

  if (is.null(specification$table)) {
    specification$table = list(
      includeRowNames = TRUE,
      includeColumnNames = TRUE,
      rules = list(
        positions = c(-1L, 0L, nrow(specification$data)),
        style = "standard"
      ),
      headingRows = list()
    )
  }

  ## Return
  specification
}

#' Build a flat-table source specification
#'
#' Converts the display matrix produced by the base flat-table formatter into
#' explicit table data. This preserves the established compact-layout choices
#' without calling \code{xtableFtable()} or scraping rendered LaTeX.
#'
#' @param x An \code{ftable} object.
#' @param method One of the base flat-table formatting methods.
#' @param separator Character separator used by compact layouts.
#'
#' @return An xtra table source specification.
#'
#' @keywords internal
.xtraFtableSpecification = function(x, method, separator) {
  formatted = format(x, quote = FALSE, method = method, lsep = separator)
  data = data.frame(formatted, check.names = FALSE, stringsAsFactors = FALSE)
  names(data) = rep("", ncol(data))
  rownames(data) = as.character(seq_len(nrow(data)))

  rowVariableCount = length(attr(x, "row.vars"))
  columnVariableCount = length(attr(x, "col.vars"))
  if (method == "non.compact") {
    headingRows = columnVariableCount + 1L
    characterColumns = rowVariableCount + 2L
  } else if (method == "row.compact") {
    headingRows = columnVariableCount
    characterColumns = rowVariableCount + 2L
  } else if (method == "col.compact") {
    headingRows = columnVariableCount + 1L
    characterColumns = rowVariableCount + 1L
  } else {
    headingRows = columnVariableCount
    characterColumns = rowVariableCount + 1L
  }

  alignment = c(rep("left", characterColumns), rep("right", ncol(data) - characterColumns))

  ## Return
  list(
    data = data,
    alignment = alignment,
    digits = rep(0L, ncol(data)),
    display = rep("string", ncol(data)),
    table = list(
      includeRowNames = FALSE,
      includeColumnNames = FALSE,
      rules = list(
        positions = unique(c(-1L, headingRows, nrow(data))),
        style = "standard"
      ),
      headingRows = list()
    )
  )
}

#' Build an analysis-of-variance source specification
#'
#' Reproduces the tabular data and column-format defaults established by
#' \code{xtable.anova()} without calling the established public API.
#'
#' @param x An \code{anova}-style data frame.
#'
#' @return An xtra table source specification.
#'
#' @keywords internal
.xtraAnovaSpecification = function(x) {
  data = data.frame(x, check.names = FALSE)
  digits = rep(2L, ncol(data))
  digits[grep("Pr\\(>", names(data))] = 4L
  digits[grep("P\\(>", names(data))] = 4L
  digits[grep("Df", names(data))] = 0L

  ## Return
  list(
    data = data,
    alignment = rep("right", ncol(data)),
    digits = digits,
    display = rep("fixed", ncol(data)),
    table = list(
      includeRowNames = TRUE,
      includeColumnNames = TRUE,
      rules = list(positions = c(-1L, 0L, nrow(data)), style = "standard"),
      headingRows = list()
    ),
    mathematicalColumnNames = grep("^Pr\\(>.*\\)$", names(data))
  )
}

#' Build a combined aov-list source specification
#'
#' Preserves the established row-bound summary representation used by
#' \code{xtable.aovlist()}.
#'
#' @param x A \code{summary.aovlist} object.
#'
#' @return An xtra table source specification.
#'
#' @keywords internal
.xtraAovListSpecification = function(x) {
  data = NULL

  for (i in seq_along(x)) {
    component = data.frame(x[[i]][[1]], check.names = FALSE)
    if (is.null(data)) {
      data = component
    } else {
      data = rbind(data, component)
    }
  }

  ## Return
  .xtraAnovaSpecification(data)
}

#' Build a coefficient-table source specification
#'
#' Converts an \code{lm} or \code{glm} summary coefficient matrix to the
#' established table layout and numeric defaults.
#'
#' @param x A \code{summary.lm} or \code{summary.glm} object.
#'
#' @return An xtra table source specification.
#'
#' @keywords internal
.xtraCoefficientSpecification = function(x) {
  data = data.frame(x$coef, check.names = FALSE)

  ## Return
  list(
    data = data,
    alignment = rep("right", ncol(data)),
    digits = c(4L, 4L, 2L, 4L),
    display = rep("fixed", ncol(data)),
    table = list(
      includeRowNames = TRUE,
      includeColumnNames = TRUE,
      rules = list(positions = c(-1L, 0L, nrow(data)), style = "standard"),
      headingRows = list()
    ),
    mathematicalColumnNames = grep("^Pr\\(>.*\\)$", names(data))
  )
}

#' Build a principal-components source specification
#'
#' Converts a loading or importance matrix to the established principal-
#' components table layout and numeric defaults.
#'
#' @param x A matrix from a \code{prcomp} or \code{summary.prcomp} object.
#'
#' @return An xtra table source specification.
#'
#' @keywords internal
.xtraPrcompSpecification = function(x) {
  data = data.frame(x, check.names = FALSE)

  ## Return
  list(
    data = data,
    alignment = rep("right", ncol(data)),
    digits = rep(4L, ncol(data)),
    display = rep("fixed", ncol(data))
  )
}

#' Convert a supported rectangular source to a data frame
#'
#' Applies the established source-class conversions needed by the
#' \code{xtra_table} renderers while preserving displayed row and column labels.
#'
#' @param x A prospective rectangular source object.
#'
#' @return A data frame containing the canonical rectangular representation.
#'
#' @keywords internal
.xtraRectangularData = function(x) {
  if (is.data.frame(x)) {
    data = x
  } else if (inherits(x, "table")) {
    data = .xtraTableData(x)
  } else if (inherits(x, "ts")) {
    data = .xtraTimeSeriesData(x)
  } else if (is.matrix(x)) {
    data = data.frame(x, check.names = FALSE)
  } else {
    stop(
      paste(
        "x must be a data frame, matrix, one- or two-dimensional table,",
        "or time-series object."
      ),
      call. = FALSE
    )
  }

  ## Return
  data
}

#' Convert a one- or two-dimensional table to a data frame
#'
#' Reproduces the rectangular conversion used by \code{xtable.table()} without
#' calling the established public API.
#'
#' @param x A \code{table} object.
#'
#' @return A data frame preserving the displayed row and column labels.
#'
#' @keywords internal
.xtraTableData = function(x) {
  dimensions = length(dim(x))

  if (dimensions == 1L) {
    matrixData = matrix(
      x,
      dimnames = list(rownames(x), names(dimnames(x)))
    )
  } else if (dimensions == 2L) {
    matrixData = matrix(
      x,
      nrow = dim(x)[1],
      ncol = dim(x)[2],
      dimnames = list(rownames(x), colnames(x))
    )
  } else {
    stop(
      "xtra_table() supports table objects of one or two dimensions only.",
      call. = FALSE
    )
  }

  ## Return
  data.frame(matrixData, check.names = FALSE)
}

#' Convert a time series to a rectangular data frame
#'
#' Reproduces the established \code{xtable.ts()} layout rules so that period
#' labels and incomplete univariate periods remain compatible with the current
#' gallery representation.
#'
#' @param x A \code{ts} object.
#'
#' @return A data frame containing the rectangular time-series layout.
#'
#' @keywords internal
.xtraTimeSeriesData = function(x) {
  dayAbbreviations = c("Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat")

  if (!is.null(ncol(x))) {
    period = trunc(time(x))
    cycleNumber = trunc(cycle(x))
    rowNames = switch(
      frequency(x),
      period,
      "Arg2",
      "Arg3",
      paste(period, c("Q1", "Q2", "Q3", "Q4")[cycleNumber], sep = " "),
      "Arg5",
      "Arg6",
      paste("Wk.", period, " ", dayAbbreviations[cycleNumber], sep = ""),
      "Arg8",
      "Arg9",
      "Arg10",
      "Arg11",
      paste(period, month.abb[cycleNumber], sep = " ")
    )
    data = data.frame(x, row.names = rowNames, check.names = FALSE)
  } else {
    columnNames = switch(
      frequency(x),
      "Value",
      "Arg2",
      "Arg3",
      c("Q1", "Q2", "Q3", "Q4"),
      "Arg5",
      "Arg6",
      dayAbbreviations,
      "Arg8",
      "Arg9",
      "Arg10",
      "Arg11",
      month.abb
    )
    rowNames = seq(from = start(x)[1], to = end(x)[1])
    data = data.frame(
      matrix(
        c(
          rep(NA, start(x)[2] - 1),
          x,
          rep(NA, frequency(x) - end(x)[2])
        ),
        ncol = frequency(x),
        byrow = TRUE
      ),
      row.names = rowNames,
      check.names = FALSE
    )
    names(data) = columnNames
  }

  ## Return
  data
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
      c("caption", "label", "includeRowNames", "includeColumnNames",
        "columnLabels", "rowNameLabel", "rules", "rotateRowNames", "rotateColumnNames",
        "headingRows", "notes")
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
    !is.na(x$table$includeColumnNames) &&
    (is.null(x$table$columnLabels) ||
       (is.character(x$table$columnLabels) &&
          length(x$table$columnLabels) == ncol(x$data) &&
          !anyNA(x$table$columnLabels) &&
          is.null(names(x$table$columnLabels)))) &&
    (is.null(x$table$rowNameLabel) ||
       (is.character(x$table$rowNameLabel) &&
          length(x$table$rowNameLabel) == 1L &&
          !is.na(x$table$rowNameLabel))) &&
    is.list(x$table$rules) &&
    identical(names(x$table$rules), c("positions", "style")) &&
    is.integer(x$table$rules$positions) &&
    !anyNA(x$table$rules$positions) &&
    all(x$table$rules$positions >= -1L & x$table$rules$positions <= nrow(x$data)) &&
    x$table$rules$style %in% c("standard", "booktabs") &&
    is.logical(x$table$rotateRowNames) && length(x$table$rotateRowNames) == 1L &&
    !is.na(x$table$rotateRowNames) &&
    is.logical(x$table$rotateColumnNames) && length(x$table$rotateColumnNames) == 1L &&
    !is.na(x$table$rotateColumnNames) &&
    is.list(x$table$headingRows) &&
    all(vapply(x$table$headingRows, .xtraValidHeadingRow, logical(1),
      columnCount = ncol(x$data) + as.integer(x$table$includeRowNames))) &&
    is.list(x$table$notes) &&
    all(vapply(x$table$notes, .xtraValidTableNote, logical(1)))

  mathematicalColumnNames = attr(x, "mathematicalColumnNames", exact = TRUE)
  validMathematicalColumnNames = is.null(mathematicalColumnNames) ||
    (is.integer(mathematicalColumnNames) &&
       !anyNA(mathematicalColumnNames) &&
       all(mathematicalColumnNames >= 1L &
             mathematicalColumnNames <= ncol(x$data)))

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
          !anyNA(x$format$digits) &&
          all(x$format$digits >= 0) &&
          ((is.null(dim(x$format$digits)) &&
              length(x$format$digits) == ncol(x$data)) ||
             (is.matrix(x$format$digits) &&
                identical(dim(x$format$digits), dim(x$data)))))) &&
    (is.null(x$format$display) ||
       (is.character(x$format$display) &&
          length(x$format$display) == ncol(x$data) &&
          !anyNA(x$format$display) &&
          all(x$format$display %in%
                c("string", "integer", "fixed", "exponential", "general")))) &&
    is.character(x$format$missingValue) &&
    length(x$format$missingValue) == 1L &&
    !is.na(x$format$missingValue)

  validLatexNames = all(
    names(x$renderers$latex) %in% c(
      "floating", "floatingEnvironment", "tablePlacement",
      "environments", "alignment", "tableCommands", "captionPosition",
      "sanitizeText", "sanitizeRowNames", "sanitizeColumnNames",
      "mathStyleExponents", "tabularEnvironment", "width", "scalebox",
      "longtableContinuation"
    )
  )
  validHtmlNames = all(
    names(x$renderers$html) %in% c("tableAttributes", "mathStyleExponents", "css", "columnSpecification")
  )
  validHtmlMathStyleExponents = is.null(x$renderers$html$mathStyleExponents) ||
    identical(x$renderers$html$mathStyleExponents, "off") ||
    identical(x$renderers$html$mathStyleExponents, "UTF-8")
  validHtmlCss = is.null(x$renderers$html$css) ||
    (is.character(x$renderers$html$css) && length(x$renderers$html$css) == 1L &&
       !is.na(x$renderers$html$css) && nzchar(x$renderers$html$css))
  validHtmlColumnSpecification = is.null(x$renderers$html$columnSpecification) ||
    (is.list(x$renderers$html$columnSpecification) &&
       identical(names(x$renderers$html$columnSpecification),
         c("alignment", "leftRules", "rightRule")) &&
       length(x$renderers$html$columnSpecification$alignment) ==
         ncol(x$data) + as.integer(x$table$includeRowNames) &&
       all(x$renderers$html$columnSpecification$alignment %in% c("left", "center", "right")) &&
       is.integer(x$renderers$html$columnSpecification$leftRules) &&
       all(x$renderers$html$columnSpecification$leftRules >= 1L &
         x$renderers$html$columnSpecification$leftRules <=
           ncol(x$data) + as.integer(x$table$includeRowNames)) &&
       is.logical(x$renderers$html$columnSpecification$rightRule) &&
       length(x$renderers$html$columnSpecification$rightRule) == 1L &&
       !is.na(x$renderers$html$columnSpecification$rightRule))
  validHtmlAttributes = is.null(x$renderers$html$tableAttributes) ||
    (is.character(x$renderers$html$tableAttributes) &&
       !is.null(names(x$renderers$html$tableAttributes)) &&
       length(x$renderers$html$tableAttributes) > 0L &&
       !anyNA(x$renderers$html$tableAttributes) &&
       !anyNA(names(x$renderers$html$tableAttributes)) &&
       all(nzchar(names(x$renderers$html$tableAttributes))) &&
       !anyDuplicated(names(x$renderers$html$tableAttributes)) &&
       all(grepl("^[A-Za-z_:][A-Za-z0-9_.:-]*$",
         names(x$renderers$html$tableAttributes))) &&
       !any(tolower(names(x$renderers$html$tableAttributes)) == "id"))
  validRenderers = is.list(x$renderers) &&
    identical(names(x$renderers), c("latex", "html")) &&
    is.list(x$renderers$latex) &&
    is.list(x$renderers$html) &&
    validLatexNames &&
    validHtmlNames &&
    validHtmlMathStyleExponents &&
    validHtmlCss &&
    validHtmlColumnSpecification &&
    validHtmlAttributes

  if (!is.data.frame(x$data) || !validNames || !validTable ||
      !validMathematicalColumnNames || !validFormat || !validRenderers) {
    stop("x is not a valid xtra_table object.", call. = FALSE)
  }

  ## Return
  invisible(x)
}


#' Validate one table-note record
#'
#' @param note A prospective table-note record.
#'
#' @return A single logical value.
#'
#' @keywords internal
.xtraValidTableNote = function(note) {
  valid = is.list(note) &&
    identical(names(note), c("text", "marker", "position")) &&
    is.character(note$text) &&
    length(note$text) == 1L &&
    !is.na(note$text) &&
    nzchar(note$text) &&
    (is.null(note$marker) ||
       (is.character(note$marker) &&
          length(note$marker) == 1L &&
          !is.na(note$marker) &&
          nzchar(note$marker))) &&
    is.character(note$position) &&
    length(note$position) == 1L &&
    !is.na(note$position) &&
    note$position %in% c("below", "above")

  ## Return
  valid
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


#' Add a table-level note
#'
#' Appends a renderer-independent note above or below an \code{xtra_table}.
#' Notes are stored semantically and are rendered safely by both the LaTeX and
#' HTML renderers. Multiple notes at each position retain their insertion order.
#'
#' @param x An \code{xtra_table} object.
#' @param text A single non-missing, non-empty character value.
#' @param marker An optional single non-missing, non-empty character value
#'   displayed before the note text.
#' @param position Whether the note is rendered below or above the table.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' data = data.frame(term = c("Intercept", "Slope"))
#'
#' table = xtra_table(data) |>
#'   add_table_note("Regression estimates", position = "above") |>
#'   add_table_note("Standard errors are shown in parentheses.") |>
#'   add_table_note("Results are preliminary.", marker = "*")
#'
#' table$table$notes
#'
#' @export
add_table_note = function(
    x,
    text,
    marker = NULL,
    position = c("below", "above")) {
  .xtraValidateObject(x)

  if (!is.character(text) || length(text) != 1L || is.na(text) ||
      !nzchar(text)) {
    stop(
      "text must be a non-missing, non-empty character value.",
      call. = FALSE
    )
  }
  if (!is.null(marker) &&
      (!is.character(marker) || length(marker) != 1L || is.na(marker) ||
         !nzchar(marker))) {
    stop(
      "marker must be NULL or a non-missing, non-empty character value.",
      call. = FALSE
    )
  }

  position = match.arg(position)

  x$table$notes[[length(x$table$notes) + 1L]] = list(
    text = text,
    marker = marker,
    position = position
  )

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

#' Set xtra table column display labels
#'
#' Sets renderer-independent labels for the ordinary column-heading row without
#' changing the source column names stored in the table data. Complete unnamed
#' vectors replace every displayed label. Fully named vectors replace only the
#' exactly matching source columns.
#'
#' @param x An \code{xtra_table} object.
#' @param labels \code{NULL} to restore the source names, an unnamed character
#'   vector with one label per data column, or a fully named character vector
#'   containing exact source-column names and their replacement labels.
#'
#' @return A modified \code{xtra_table} object. The input object and its source
#'   column names are not modified in place.
#'
#' @details
#' Named replacements are matched exactly against \code{names(x$data)}. Partial
#' matching, case conversion, and syntactic-name conversion are not performed.
#' Complete inline mathematical fragments delimited by \code{$...$} or
#' \code{\\(...\\)} are preserved by both renderers. Other labels are escaped as
#' ordinary text by the selected renderer.
#'
#' @examples
#' data = data.frame(
#'   term = c("Intercept", "Slope"),
#'   estimate = c(1.25, 0.75),
#'   check.names = FALSE
#' )
#'
#' table = xtra_table(data) |>
#'   set_column_labels(c(
#'     term = "Model term",
#'     estimate = "$\\\\hat{\\\\beta}$"
#'   ))
#'
#' names(table$data)
#' table$table$columnLabels
#'
#' @export
set_column_labels = function(x, labels) {
  .xtraValidateObject(x)

  if (is.null(labels)) {
    x$table["columnLabels"] = list(NULL)

    ## Return
    return(x)
  }
  if (!is.character(labels) || anyNA(labels)) {
    stop("labels must be NULL or a non-missing character vector.", call. = FALSE)
  }

  labelNames = names(labels)
  hasNames = !is.null(labelNames)
  if (!hasNames) {
    if (length(labels) != ncol(x$data)) {
      stop("unnamed labels must contain one value per data column.", call. = FALSE)
    }
    resolved = unname(labels)
  } else {
    if (length(labels) == 0L || anyNA(labelNames) || any(!nzchar(labelNames))) {
      stop("named labels must have non-empty source-column names.", call. = FALSE)
    }
    if (anyDuplicated(labelNames)) {
      stop("named labels must have unique non-empty source-column names.", call. = FALSE)
    }
    if (anyDuplicated(names(x$data))) {
      stop("named labels require unique source column names.", call. = FALSE)
    }
    unknown = setdiff(labelNames, names(x$data))
    if (length(unknown) > 0L) {
      stop(
        paste0("unknown source column name: ", paste(unknown, collapse = ", "), "."),
        call. = FALSE
      )
    }
    resolved = names(x$data)
    resolved[match(labelNames, names(x$data))] = unname(labels)
  }

  x$table$columnLabels = unname(resolved)
  .xtraValidateObject(x)

  ## Return
  x
}


#' Set the xtra table row-name column display label
#'
#' Sets an optional renderer-independent heading for the row-name column without
#' changing the row names stored in the table data. The label is displayed only
#' when both row names and ordinary column headings are included.
#'
#' @param x An \code{xtra_table} object.
#' @param label \code{NULL} to retain the blank row-name heading cell, or one
#'   non-missing character value to display in that cell.
#'
#' @return A modified \code{xtra_table} object. The input object and its row
#'   names are not modified in place.
#'
#' @details
#' Complete inline mathematical fragments delimited by \code{$...$} or
#' \code{\\(...\\)} are preserved by both renderers. Other labels are escaped
#' as ordinary text by the selected renderer.
#'
#' @examples
#' data = data.frame(
#'   estimate = c(1.25, 0.75),
#'   row.names = c("Intercept", "Slope")
#' )
#'
#' table = xtra_table(data) |>
#'   set_row_name_label("Model term")
#'
#' rownames(table$data)
#' table$table$rowNameLabel
#'
#' @export
set_row_name_label = function(x, label) {
  .xtraValidateObject(x)

  if (is.null(label)) {
    x$table["rowNameLabel"] = list(NULL)

    ## Return
    return(x)
  }
  if (!is.character(label) || length(label) != 1L || is.na(label)) {
    stop("label must be NULL or one non-missing character value.", call. = FALSE)
  }

  x$table$rowNameLabel = unname(label)
  .xtraValidateObject(x)

  ## Return
  x
}

#' Format the xtra table row-name column label for LaTeX
#'
#' @param x A validated \code{xtra_table} object.
#' @param config Resolved LaTeX renderer configuration.
#'
#' @return One rendered LaTeX heading value.
#'
#' @keywords internal
.xtraFormatLatexRowNameLabel = function(x, config) {
  label = x$table$rowNameLabel
  if (is.null(label)) {
    label = ""
  } else if (!.xtraIsCompleteInlineMath(label)) {
    label = config$sanitizeColumnNames(label)
  }

  ## Return
  label
}

#' Resolve xtra table column display labels
#'
#' @param x A validated \code{xtra_table} object.
#'
#' @return A complete unnamed character vector in source-column order.
#'
#' @keywords internal
.xtraResolveColumnLabels = function(x) {
  labels = x$table$columnLabels
  if (is.null(labels)) {
    labels = names(x$data)
  }

  ## Return
  unname(labels)
}

#' Expand a compact column-format specification
#'
#' @param value A character specification.
#' @param count Required number of columns.
#' @param mapping Named mapping from compact codes to stored values.
#' @param argument Argument name used in error messages.
#' @return A character vector of length \code{count}.
#' @keywords internal
.xtraExpandCompactSpecification = function(value, count, mapping, argument) {
  allowedValues = unname(mapping)
  codePattern = paste0("^[", paste0(names(mapping), collapse = ""), "]+$")
  repetitionPattern = paste0(
    "^\\*\\{([0-9]+)\\}\\{([",
    paste0(names(mapping), collapse = ""),
    "])\\}$"
  )

  if (length(value) == 1L && grepl(repetitionPattern, value)) {
    repetitions = as.integer(sub(repetitionPattern, "\\1", value))
    code = sub(repetitionPattern, "\\2", value)
    value = rep(unname(mapping[code]), repetitions)
  } else if (length(value) == 1L && grepl(codePattern, value)) {
    codes = strsplit(value, "", fixed = TRUE)[[1]]
    value = unname(mapping[codes])
  } else if (all(value %in% names(mapping))) {
    value = unname(mapping[value])
  } else if (all(value %in% allowedValues)) {
    value = value
  } else {
    stop(paste0(argument, " contains an unsupported specification."), call. = FALSE)
  }

  if (length(value) == 1L) {
    value = rep(value, count)
  }
  if (length(value) != count) {
    stop(
      paste0(argument, " must expand to one value per data column."),
      call. = FALSE
    )
  }

  ## Return
  value
}

#' Set xtra table column alignment
#'
#' Sets renderer-independent alignment instructions for the displayed columns of an
#' \code{xtra_table} object. With no \code{alignment} argument, alignment is
#' inferred using the historical \code{xalign()} rules. Explicit specifications
#' may use full names, compact \code{l}, \code{c}, and \code{r} codes, or a
#' LaTeX-style repetition such as \code{"*{6}{r}"}.
#'
#' @param x An \code{xtra_table} object.
#' @param alignment Missing for automatic inference; \code{NULL} to clear the
#'   setting; or a character specification. A scalar full name or one-letter
#'   code is recycled. A compact string and \code{"*{n}{code}"} form must
#'   expand to the number of displayed columns when row names are included; the
#'   leading value controls the row-name column. Data-column-only specifications
#'   remain accepted for compatibility.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' data = data.frame(term = c("Intercept", "Slope"), estimate = c(1.25, 0.75))
#'
#' table = xtra_table(data) |>
#'   set_alignment()
#'
#' table$format$alignment
#'
#' @export
set_alignment = function(x, alignment) {
  .xtraValidateObject(x)

  if (missing(alignment)) {
    codes = xalign(x$data, pad = FALSE)
    alignment = unname(c(l = "left", c = "center", r = "right")[codes])
  } else if (!is.null(alignment)) {
    allowedAlignment = c("left", "center", "right")
    validFullNames = is.character(alignment) && length(alignment) > 0L &&
      !anyNA(alignment) && all(alignment %in% allowedAlignment)

    validAlignmentLengths = c(1L, ncol(x$data))
    if (x$table$includeRowNames) {
      validAlignmentLengths = c(validAlignmentLengths, ncol(x$data) + 1L)
    }
    if (validFullNames && !(length(alignment) %in% validAlignmentLengths)) {
      stop(
        paste0(
          "alignment must be NULL or a character vector of length one or ",
          "the number of data columns, containing only left, center, or right."
        ),
        call. = FALSE
      )
    }
    if (!is.character(alignment) || length(alignment) == 0L || anyNA(alignment)) {
      stop(
        paste0(
          "alignment must be NULL or a character vector of length one or ",
          "the number of data columns, containing only left, center, or right."
        ),
        call. = FALSE
      )
    }
    displayedCount = ncol(x$data) + as.integer(x$table$includeRowNames)
    displayedCompact = length(alignment) == 1L && grepl(
      paste0("^[lcr]{", displayedCount, "}$"),
      alignment
    )
    displayedRepetition = length(alignment) == 1L && grepl(
      paste0("^\\*\\{", displayedCount, "\\}\\{[lcr]\\}$"),
      alignment
    )
    requestedCount = if (x$table$includeRowNames && (
      length(alignment) == displayedCount ||
      displayedCompact ||
      displayedRepetition
    )) displayedCount else ncol(x$data)
    alignment = .xtraExpandCompactSpecification(
      alignment,
      requestedCount,
      c(l = "left", c = "center", r = "right"),
      "alignment"
    )
    if (x$table$includeRowNames && length(alignment) == displayedCount) {
      rowNameAlignment = alignment[[1L]]
      alignment = alignment[-1L]
      attr(alignment, "rowNameAlignment") = rowNameAlignment
    }
  }

  x$format["alignment"] = list(alignment)

  ## Return
  x
}

#' Set xtra table digits
#'
#' Sets renderer-independent digit instructions for an \code{xtra_table}
#' object. With no \code{digits} argument, digits are inferred
#' using the historical \code{xdigits()} rules.
#'
#' @param x An \code{xtra_table} object.
#' @param digits Missing for automatic inference; \code{NULL} to clear the
#'   setting; a non-negative integer vector of length one or the number of data
#'   columns; when row names are included, an xtable-compatible vector may contain
#'   one additional leading value for the row-name column (normally zero); or a
#'   non-negative integer matrix matching the data. A scalar is recycled across
#'   all data columns.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' data = data.frame(term = c("Intercept", "Slope"), estimate = c(1.25, 0.75))
#'
#' table = xtra_table(data) |>
#'   format_digits()
#'
#' table$format$digits
#'
#' @export
format_digits = function(x, digits) {
  .xtraValidateObject(x)

  if (missing(digits)) {
    digits = as.integer(xdigits(x$data, pad = FALSE))
  } else if (!is.null(digits)) {
    validValues = is.numeric(digits) && !anyNA(digits) &&
      all(is.finite(digits)) && all(digits >= 0) &&
      all(digits == as.integer(digits))
    validShape = if (is.matrix(digits)) {
      identical(dim(digits), dim(x$data))
    } else {
      length(digits) %in% c(
        1L, ncol(x$data),
        ncol(x$data) + as.integer(x$table$includeRowNames)
      )
    }

    if (!validValues || !validShape) {
      stop(
        paste0(
          "digits must be NULL, a non-negative integer vector of length ",
          "one or the number of data columns, or a matrix matching the data."
        ),
        call. = FALSE
      )
    }

    if (is.matrix(digits)) {
      storage.mode(digits) = "integer"
    } else {
      digits = as.integer(digits)
      if (x$table$includeRowNames && length(digits) == ncol(x$data) + 1L) {
        digits = digits[-1L]
      }
      digits = rep(digits, length.out = ncol(x$data))
    }
  }

  x$format["digits"] = list(digits)

  ## Return
  x
}

#' Set a renderer-independent column specification
#'
#' Configures the portable \code{l}, \code{c}, \code{r}, and \code{|} subset
#' of LaTeX tabular column specifications for both the LaTeX and HTML
#' renderers. Use \code{set_latex_alignment()} when a LaTeX-only specification
#' requires constructs outside this portable subset.
#'
#' @param x An \code{xtra_table} object.
#' @param specification \code{NULL}, or one specification with one alignment
#'   letter per displayed column and optional vertical bars. When row names are
#'   included, the first letter configures the row-name column.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' table = xtra_table(data.frame(a = 1, b = 2, c = 3)) |>
#'   omit_row_names() |>
#'   set_column_specification("l|c|r")
#'
#' render_latex(table)
#' render_html(table)
#'
#' @export
set_column_specification = function(x, specification = NULL) {
  .xtraValidateObject(x)
  x = set_html_column_specification(x, specification)
  x = set_latex_alignment(x, specification)

  ## Return
  x
}

#' Set xtra table display formats
#'
#' Sets renderer-independent display-format instructions for the data columns
#' of an \code{xtra_table} object. With no \code{display} argument, display
#' formats are inferred using the historical \code{xdisplay()} rules. Explicit
#' specifications may use full names, compact \code{s}, \code{d}, \code{f},
#' \code{e}, and \code{g} codes, or a repetition such as \code{"*{6}{f}"}.
#'
#' @param x An \code{xtra_table} object.
#' @param display Missing for automatic inference; \code{NULL} to clear the
#'   setting; or a character specification. A scalar full name or one-letter
#'   code is recycled. A compact string and \code{"*{n}{code}"} form must
#'   expand to the number of displayed columns when row names are included; the
#'   leading value is the row-name-column placeholder. Data-column-only
#'   specifications remain accepted for compatibility.
#'
#' @return A modified \code{xtra_table} object. The input object is not modified
#'   in place.
#'
#' @examples
#' data = data.frame(term = c("Intercept", "Slope"), estimate = c(1.25, 0.75))
#'
#' table = xtra_table(data) |>
#'   set_display()
#'
#' table$format$display
#'
#' @export
set_display = function(x, display) {
  .xtraValidateObject(x)

  displayCodes = c(
    s = "string", d = "integer", f = "fixed",
    e = "exponential", g = "general"
  )

  if (missing(display)) {
    codes = xdisplay(x$data, pad = FALSE)
    display = unname(displayCodes[codes])
  } else if (!is.null(display)) {
    allowedDisplay = unname(displayCodes)
    validFullNames = is.character(display) && length(display) > 0L &&
      !anyNA(display) && all(display %in% allowedDisplay)

    validDisplayLengths = c(1L, ncol(x$data))
    if (x$table$includeRowNames) {
      validDisplayLengths = c(validDisplayLengths, ncol(x$data) + 1L)
    }
    if (validFullNames && !(length(display) %in% validDisplayLengths)) {
      stop(
        paste0(
          "display must be NULL or a character vector of length one or the ",
          "number of data columns, containing only string, integer, fixed, ",
          "exponential, or general."
        ),
        call. = FALSE
      )
    }
    if (!is.character(display) || length(display) == 0L || anyNA(display)) {
      stop(
        paste0(
          "display must be NULL or a character vector of length one or the ",
          "number of data columns, containing only string, integer, fixed, ",
          "exponential, or general."
        ),
        call. = FALSE
      )
    }

    compactDisplay = all(display %in% names(displayCodes)) ||
      (length(display) == 1L && (
        grepl("^[sdfeg]+$", display) || grepl("[*{}]", display)
      ))
    if (!validFullNames && !compactDisplay) {
      stop(
        paste0(
          "display must be NULL or a character vector of length one or the ",
          "number of data columns, containing only string, integer, fixed, ",
          "exponential, or general."
        ),
        call. = FALSE
      )
    }

    displayedCount = ncol(x$data) + as.integer(x$table$includeRowNames)
    displayedCompact = length(display) == 1L && grepl(
      paste0("^[sdfeg]{", displayedCount, "}$"),
      display
    )
    displayedRepetition = length(display) == 1L && grepl(
      paste0("^\\*\\{", displayedCount, "\\}\\{[sdfeg]\\}$"),
      display
    )
    requestedCount = if (x$table$includeRowNames && (
      length(display) == displayedCount ||
      displayedCompact ||
      displayedRepetition
    )) displayedCount else ncol(x$data)
    display = .xtraExpandCompactSpecification(
      display,
      requestedCount,
      displayCodes,
      "display"
    )
    if (x$table$includeRowNames && length(display) == displayedCount) {
      display = display[-1L]
    }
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


#' Configure xtra table LaTeX output
#'
#' These functions set renderer-specific LaTeX configuration while leaving the
#' logical table and HTML renderer state unchanged.
#'
#' @param x An \code{xtra_table} object.
#' @param floating A single non-missing logical value.
#' @param environment A single non-empty character value naming the floating
#'   environment.
#' @param placement \code{NULL}, or a single character value containing only
#'   \code{h}, \code{t}, \code{b}, \code{p}, and \code{!}.
#' @param environments \code{NULL}, or a character vector of nested LaTeX
#'   environments. The special value \code{"center"} emits \code{\\centering};
#'   an empty string emits nothing.
#' @param alignment \code{NULL}, or a single non-empty raw LaTeX tabular
#'   alignment specification.
#' @param commands \code{NULL}, or a character vector of table-level LaTeX
#'   commands inserted before the tabular environment.
#' @param position Either \code{"bottom"} or \code{"top"}.
#'
#' @return A modified \code{xtra_table} object.
#'
#' @examples
#' table = xtra_table(data.frame(x = 1:2)) |>
#'   set_latex_floating(TRUE) |>
#'   set_latex_placement("ht") |>
#'   set_latex_environments("center") |>
#'   set_latex_alignment("|r|r|")
#'
#' @export
set_latex_floating = function(x, floating = TRUE) {
  .xtraValidateObject(x)
  if (!is.logical(floating) || length(floating) != 1L || is.na(floating)) {
    stop("floating must be a single non-missing logical value.", call. = FALSE)
  }
  x$renderers$latex$floating = floating
  ## Return
  x
}

#' @rdname set_latex_floating
#' @export
set_latex_floating_environment = function(x, environment = "table") {
  .xtraValidateObject(x)
  if (!is.character(environment) || length(environment) != 1L ||
      is.na(environment) || !nzchar(environment)) {
    stop("environment must be a single non-empty character value.", call. = FALSE)
  }
  x$renderers$latex$floatingEnvironment = environment
  ## Return
  x
}

#' @rdname set_latex_floating
#' @export
set_latex_placement = function(x, placement = "ht") {
  .xtraValidateObject(x)
  if (!is.null(placement) &&
      (!is.character(placement) || length(placement) != 1L ||
       is.na(placement) || grepl("[^htbp!]", placement))) {
    stop("placement must be NULL or contain only h, t, b, p, and !.", call. = FALSE)
  }
  x$renderers$latex["tablePlacement"] = list(placement)
  ## Return
  x
}

#' @rdname set_latex_floating
#' @export
set_latex_environments = function(x, environments = "center") {
  .xtraValidateObject(x)
  if (!is.null(environments) &&
      (!is.character(environments) || anyNA(environments))) {
    stop("environments must be NULL or a character vector.", call. = FALSE)
  }
  x$renderers$latex["environments"] = list(environments)
  ## Return
  x
}

#' @rdname set_latex_floating
#' @export
set_latex_alignment = function(x, alignment) {
  .xtraValidateObject(x)
  if (!is.null(alignment) &&
      (!is.character(alignment) || length(alignment) != 1L ||
       is.na(alignment) || !nzchar(alignment))) {
    stop("alignment must be NULL or a single non-empty character value.", call. = FALSE)
  }
  x$renderers$latex["alignment"] = list(alignment)
  ## Return
  x
}

#' @rdname set_latex_floating
#' @export
set_latex_table_commands = function(x, commands = NULL) {
  .xtraValidateObject(x)
  if (!is.null(commands) && (!is.character(commands) || anyNA(commands))) {
    stop("commands must be NULL or a character vector.", call. = FALSE)
  }
  x$renderers$latex["tableCommands"] = list(commands)
  ## Return
  x
}

#' @rdname set_latex_floating
#' @export
set_latex_caption_position = function(x, position = c("bottom", "top")) {
  .xtraValidateObject(x)
  position = match.arg(position)
  x$renderers$latex$captionPosition = position
  ## Return
  x
}

#' Configure advanced xtra table LaTeX structures
#'
#' Sets whole-table LaTeX structures needed by advanced gallery examples. The
#' settings remain isolated under the LaTeX renderer and do not affect HTML.
#'
#' @param x An \code{xtra_table} object.
#' @param environment A single non-empty LaTeX tabular environment name.
#' @param width \code{NULL}, or a single non-empty raw LaTeX width expression.
#' @param scale \code{NULL}, or a single positive finite numeric scale.
#' @param enabled A single non-missing logical value.
#' @param text Text shown in the longtable continuation footer.
#'
#' @return A modified \code{xtra_table} object.
#'
#' @examples
#' table = xtra_table(data.frame(x = 1:3)) |>
#'   set_latex_tabular_environment("longtable") |>
#'   set_latex_longtable_continuation()
#' cat(render_latex(table))
#'
#' @export
set_latex_tabular_environment = function(x, environment = "tabular") {
  .xtraValidateObject(x)
  if (!is.character(environment) || length(environment) != 1L ||
      is.na(environment) || !nzchar(environment)) {
    stop("environment must be a single non-empty character value.", call. = FALSE)
  }
  x$renderers$latex$tabularEnvironment = environment
  if (identical(environment, "longtable")) {
    x$renderers$latex$floating = FALSE
  }
  ## Return
  x
}

#' @rdname set_latex_tabular_environment
#' @export
set_latex_width = function(x, width = NULL) {
  .xtraValidateObject(x)
  if (!is.null(width) && (!is.character(width) || length(width) != 1L ||
      is.na(width) || !nzchar(width))) {
    stop("width must be NULL or a single non-empty character value.", call. = FALSE)
  }
  x$renderers$latex["width"] = list(width)
  ## Return
  x
}

#' @rdname set_latex_tabular_environment
#' @export
set_latex_scalebox = function(x, scale = NULL) {
  .xtraValidateObject(x)
  if (!is.null(scale) && (!is.numeric(scale) || length(scale) != 1L ||
      is.na(scale) || !is.finite(scale) || scale <= 0)) {
    stop("scale must be NULL or a single positive finite number.", call. = FALSE)
  }
  x$renderers$latex["scalebox"] = list(scale)
  ## Return
  x
}

#' @rdname set_latex_tabular_environment
#' @export
set_latex_longtable_continuation = function(
    x, enabled = TRUE, text = "Continued on next page") {
  .xtraValidateObject(x)
  if (!is.logical(enabled) || length(enabled) != 1L || is.na(enabled)) {
    stop("enabled must be a single non-missing logical value.", call. = FALSE)
  }
  if (!is.character(text) || length(text) != 1L || is.na(text)) {
    stop("text must be a single non-missing character value.", call. = FALSE)
  }
  x$renderers$latex$longtableContinuation = list(enabled = enabled, text = text)
  ## Return
  x
}

#' Configure LaTeX sanitisation and exponent formatting
#'
#' Sets explicit LaTeX sanitisation functions for ordinary cells, row names,
#' and column names. Supplying \code{identity} deliberately opts the selected
#' scope into raw LaTeX markup. Math-style exponents are applied before text
#' sanitisation.
#'
#' @param x An \code{xtra_table} object.
#' @param text A function used for ordinary cell text and metadata.
#' @param rowNames A function used for row names.
#' @param columnNames A function used for column names.
#' @param style One of \code{"off"}, \code{"inline"},
#'   \code{"ensuremath"}, or \code{"UTF-8"}; or a single logical value.
#'   \code{TRUE} selects inline math and \code{FALSE} disables conversion.
#'
#' @return A modified \code{xtra_table} object.
#'
#' @examples
#' table = xtra_table(data.frame(value = "Value_is $10^{-2}$")) |>
#'   set_latex_sanitizers(text = identity)
#'
#' @export
set_latex_sanitizers = function(x, text = .xtraEscapeLatex,
                                 rowNames = .xtraEscapeLatex,
                                 columnNames = .xtraEscapeLatex) {
  .xtraValidateObject(x)
  values = list(text = text, rowNames = rowNames, columnNames = columnNames)
  if (!all(vapply(values, is.function, logical(1)))) {
    stop("sanitizers must be functions.", call. = FALSE)
  }
  x$renderers$latex$sanitizeText = text
  x$renderers$latex$sanitizeRowNames = rowNames
  x$renderers$latex$sanitizeColumnNames = columnNames
  ## Return
  x
}

#' Configure renderer-independent exponent formatting
#'
#' Configures the portable exponent styles supported by both the LaTeX and
#' HTML renderers. The setting is stored for both renderers so that the same
#' table object can be rendered reproducibly in either format.
#'
#' @param x An \code{xtra_table} object.
#' @param style Either \code{"off"} or \code{"UTF-8"}.
#' @return A modified \code{xtra_table} object.
#' @examples
#' table = xtra_table(data.frame(value = c(1.2e-5, 3.4e6))) |>
#'   set_display("exponential") |>
#'   set_math_style_exponents("UTF-8")
#' cat(render_latex(table))
#' cat(render_html(table))
#' @export
set_math_style_exponents = function(x, style = c("off", "UTF-8")) {
  .xtraValidateObject(x)
  style = match.arg(style)
  x = set_latex_math_style_exponents(x, style)
  x = set_html_math_style_exponents(x, style)

  ## Return
  x
}

#' @rdname set_latex_sanitizers
#' @export
set_latex_math_style_exponents = function(
    x, style = c("off", "inline", "ensuremath", "UTF-8")) {
  .xtraValidateObject(x)
  if (is.logical(style)) {
    if (length(style) != 1L || is.na(style)) {
      stop("style must be a single non-missing logical value or supported style name.", call. = FALSE)
    }
    style = if (style) "inline" else "off"
  } else {
    supportedStyles = c("off", "inline", "ensuremath", "UTF-8")
    if (length(style) != 1L || is.na(style) || !style %in% supportedStyles) {
      stop(
        "style must be a single non-missing logical value or supported style name.",
        call. = FALSE
      )
    }
  }
  x$renderers$latex$mathStyleExponents = style
  ## Return
  x
}

#' Apply math-style exponent formatting
#'
#' @param x A character vector of formatted values.
#' @param style A validated exponent style.
#' @param sanitizer A function used for ordinary text.
#' @return A character vector.
#' @keywords internal
.xtraApplyMathStyleExponents = function(
    x, style, sanitizer = .xtraEscapeLatex) {
  convertOne = function(value) {
    pattern = "^([+-]?[0-9.]+)[eE]([+-]?)([0-9]+)$"
    if (!grepl(pattern, value)) {
      return(sanitizer(value))
    }

    mantissa = sanitizer(sub(pattern, "\\1", value))
    sign = sub(pattern, "\\2", value)
    exponent = sub(pattern, "\\3", value)
    exponent = sub("^0+", "", exponent)
    if (exponent == "") {
      exponent = "0"
    }
    if (sign == "-") {
      exponent = paste0("-", exponent)
    }

    if (style == "off") {
      result = sanitizer(value)
    } else if (style == "UTF-8") {
      symbols = c(
        "-" = "\u207b", "0" = "\u2070", "1" = "\u00b9",
        "2" = "\u00b2", "3" = "\u00b3", "4" = "\u2074",
        "5" = "\u2075", "6" = "\u2076", "7" = "\u2077",
        "8" = "\u2078", "9" = "\u2079"
      )
      characters = strsplit(exponent, "", fixed = TRUE)[[1]]
      superscript = paste0(unname(symbols[characters]), collapse = "")
      result = paste0(mantissa, " \u00d7 10", superscript)
    } else {
      expression = paste0(mantissa, " \\times 10^{", exponent, "}")
      if (style == "ensuremath") {
        result = paste0("\\ensuremath{", expression, "}")
      } else {
        result = paste0("$", expression, "$")
      }
    }

    ## Return
    result
  }

  ## Return
  vapply(x, convertOne, character(1))
}

#' Set horizontal rules for an xtra table
#'
#' Stores logical row boundaries at which renderers should draw horizontal
#' rules. Position \code{-1} is before the heading area, position \code{0} is
#' after the heading area, and positive positions are after data rows.
#'
#' @param x An \code{xtra_table} object.
#' @param positions Integer rule positions between \code{-1} and the number of
#'   data rows. Use \code{integer()} to suppress all rules.
#' @param style Either \code{"standard"} or \code{"booktabs"}.
#' @return A modified \code{xtra_table} object.
#' @examples
#' table = xtra_table(data.frame(a = 1:3)) |>
#'   set_horizontal_rules(c(-1, 0, 1, 3), style = "booktabs")
#' cat(render_latex(table))
#' @export
set_horizontal_rules = function(x, positions, style = c("standard", "booktabs")) {
  .xtraValidateObject(x)
  style = match.arg(style)
  if (!is.numeric(positions) || anyNA(positions) ||
      any(positions != as.integer(positions))) {
    stop("positions must contain whole numbers.", call. = FALSE)
  }
  positions = as.integer(positions)
  if (any(positions < -1L | positions > nrow(x$data))) {
    stop("positions must be between -1 and the number of data rows.", call. = FALSE)
  }
  x$table$rules = list(positions = unique(positions), style = style)
  ## Return
  x
}

#' Rotate displayed row and column names
#'
#' @param x An \code{xtra_table} object.
#' @param rowNames Whether displayed row names are rotated.
#' @param columnNames Whether displayed column names are rotated.
#' @return A modified \code{xtra_table} object.
#' @examples
#' table = xtra_table(data.frame(value = 1:2)) |>
#'   set_name_rotation(rowNames = TRUE, columnNames = TRUE)
#' cat(render_latex(table))
#' @export
set_name_rotation = function(x, rowNames = FALSE, columnNames = FALSE) {
  .xtraValidateObject(x)
  values = list(rowNames = rowNames, columnNames = columnNames)
  if (!all(vapply(values, function(value) {
    is.logical(value) && length(value) == 1L && !is.na(value)
  }, logical(1)))) {
    stop("rowNames and columnNames must be single logical values.", call. = FALSE)
  }
  x$table$rotateRowNames = rowNames
  x$table$rotateColumnNames = columnNames
  ## Return
  x
}

#' Add a structured heading row
#'
#' Adds a renderer-independent heading row made from labelled cells and column
#' spans. This supports simple grouped headings without accepting raw renderer
#' commands.
#'
#' @param x An \code{xtra_table} object.
#' @param labels Character labels for the heading cells.
#' @param spans Positive integer column spans. Their sum must equal the number
#'   of displayed columns, including the row-name column when present.
#' @param position Either \code{"before"} or \code{"after"}, relative to the
#'   ordinary column-name row.
#' @return A modified \code{xtra_table} object.
#' @examples
#' table = xtra_table(matrix(1:4, nrow = 2)) |>
#'   add_heading_row(c("", "Measurements"), c(1, 2), "before")
#' cat(render_html(table))
#' @export
add_heading_row = function(x, labels, spans, position = c("before", "after")) {
  .xtraValidateObject(x)
  position = match.arg(position)
  if (!is.character(labels) || anyNA(labels) || !is.numeric(spans) ||
      anyNA(spans) || any(spans != as.integer(spans)) || any(spans < 1L) ||
      length(labels) != length(spans)) {
    stop("labels and spans must define matching non-missing heading cells.", call. = FALSE)
  }
  spans = as.integer(spans)
  columnCount = ncol(x$data) + as.integer(x$table$includeRowNames)
  if (sum(spans) != columnCount) {
    stop("spans must cover every displayed column.", call. = FALSE)
  }
  x$table$headingRows[[length(x$table$headingRows) + 1L]] = list(
    labels = labels, spans = spans, position = position
  )
  ## Return
  x
}

#' Validate one structured heading row
#' @param x A prospective heading-row specification.
#' @param columnCount Number of displayed columns.
#' @return A single logical value.
#' @keywords internal
.xtraValidHeadingRow = function(x, columnCount) {
  is.list(x) && identical(names(x), c("labels", "spans", "position")) &&
    is.character(x$labels) && !anyNA(x$labels) &&
    is.integer(x$spans) && !anyNA(x$spans) && all(x$spans > 0L) &&
    length(x$labels) == length(x$spans) && sum(x$spans) == columnCount &&
    x$position %in% c("before", "after")
}

#' Render a logical LaTeX rule
#' @param position Logical rule position.
#' @param rowCount Number of data rows.
#' @param style Rule style.
#' @return A LaTeX rule command.
#' @keywords internal
.xtraLatexRule = function(position, rowCount, style) {
  if (style == "standard") {
    rule = "  \\hline"
  } else if (position == -1L) {
    rule = "  \\toprule"
  } else if (position == rowCount) {
    rule = "  \\bottomrule"
  } else {
    rule = "  \\midrule"
  }
  ## Return
  rule
}

#' Render structured LaTeX heading rows
#' @param x A validated \code{xtra_table} object.
#' @param position Heading-row position.
#' @param config Resolved LaTeX configuration.
#' @return Character vector of rendered rows.
#' @keywords internal
.xtraLatexHeadingRows = function(x, position, config) {
  rows = x$table$headingRows[vapply(x$table$headingRows, function(row) {
    row$position == position
  }, logical(1))]
  result = character()
  for (row in rows) {
    cells = mapply(function(label, span) {
      value = config$sanitizeColumnNames(label)
      if (span == 1L) value else paste0("\\multicolumn{", span, "}{c}{", value, "}")
    }, row$labels, row$spans, USE.NAMES = FALSE)
    result = c(result, paste0("  ", paste(cells, collapse = " & "), " \\\\"))
  }
  ## Return
  result
}

#' Resolve xtra table LaTeX renderer configuration
#'
#' @param x A validated \code{xtra_table} object.
#' @return A complete list of supported LaTeX renderer settings.
#' @keywords internal
.xtraResolveLatexConfiguration = function(x) {
  defaults = list(
    floating = getOption("xtra_table.floating", TRUE),
    floatingEnvironment = "table",
    tablePlacement = NULL,
    environments = "center",
    alignment = NULL,
    tabularEnvironment = "tabular",
    width = NULL,
    scalebox = NULL,
    longtableContinuation = list(enabled = FALSE, text = "Continued on next page"),
    tableCommands = NULL,
    captionPosition = "bottom",
    sanitizeText = .xtraEscapeLatex,
    sanitizeRowNames = .xtraEscapeLatex,
    sanitizeColumnNames = .xtraEscapeLatex,
    mathStyleExponents = "off"
  )
  defaults[names(x$renderers$latex)] = x$renderers$latex
  ## Return
  defaults
}

#' Render configured table notes as LaTeX
#'
#' @param x A validated \code{xtra_table} object.
#' @param config Resolved LaTeX renderer configuration.
#' @param position Note position to render.
#'
#' @return A character vector containing zero or more note lines.
#'
#' @keywords internal
.xtraLatexTableNotes = function(x, config, position) {
  notes = x$table$notes[vapply(x$table$notes, function(note) {
    identical(note$position, position)
  }, logical(1))]
  lines = character()
  for (note in notes) {
    marker = if (is.null(note$marker)) {
      ""
    } else {
      paste0("\\textsuperscript{", config$sanitizeText(note$marker), "} ")
    }
    lines = c(
      lines,
      paste0("{\\footnotesize ", marker, config$sanitizeText(note$text), "\\par}")
    )
  }

  ## Return
  lines
}

#' Render an xtra table as LaTeX
#'
#' Renders a validated \code{xtra_table} object as a deterministic LaTeX table
#' fragment. Rendering is side-effect free: the result is returned as a single
#' character value and is neither printed nor written to a file.
#'
#' @param x An \code{xtra_table} object.
#'
#' @return A single character value of class \code{"xtra_table_latex"}
#'   containing the rendered LaTeX table.
#'
#' @details
#' The initial renderer supports the current renderer-independent table and
#' formatting state. It includes row and column names according to the logical
#' table state, applies alignment, digits, display, and missing-value settings,
#' and emits caption and label metadata when present. Column headings are
#' emitted as scoped column headers, structured spanning headings as column
#' groups, and included row names as scoped row headers.
#'
#' Supported renderer-specific settings control floating output, placement,
#' nested environments, raw tabular alignment, table-level commands, and
#' caption position. Text values are escaped for ordinary LaTeX table use.
#' The default floating setting is read from the \code{xtra_table.floating}
#' option and defaults to \code{TRUE} when that option is unset.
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
#' print(latex)
#'
#' @export
render_latex = function(x) {
  .xtraValidateObject(x)
  config = .xtraResolveLatexConfiguration(x)
  alignment = if (is.null(config$alignment)) {
    paste0(.xtraResolveLatexAlignment(x), collapse = "")
  } else {
    config$alignment
  }
  cells = .xtraFormatLatexCells(x, config)
  lines = character()

  if (config$floating) {
    placement = if (is.null(config$tablePlacement)) "" else paste0("[", config$tablePlacement, "]")
    lines = c(lines, paste0("\\begin{", config$floatingEnvironment, "}", placement))
    if (!is.null(config$environments)) {
      for (environment in config$environments) {
        if (environment == "") {
          next
        } else if (environment == "center") {
          lines = c(lines, "\\centering")
        } else {
          lines = c(lines, paste0("\\begin{", environment, "}"))
        }
      }
    }
  }
  hasTableCommands = !is.null(config$tableCommands)
  if (hasTableCommands) {
    lines = c(lines, "\\begingroup", config$tableCommands)
  }
  isLongtable = identical(config$tabularEnvironment, "longtable")
  if (!isLongtable && !is.null(x$table$caption) && config$captionPosition == "top") {
    lines = c(lines, paste0("\\caption{", config$sanitizeText(x$table$caption), "}"))
  }
  if (!isLongtable && !is.null(x$table$label) && config$captionPosition == "top") {
    lines = c(lines, paste0("\\label{", config$sanitizeText(x$table$label), "}"))
  }

  lines = c(lines, .xtraLatexTableNotes(x, config, "above"))

  if (!is.null(config$scalebox)) {
    lines = c(lines, paste0("\\scalebox{", config$scalebox, "}{"))
  }
  if (is.null(config$width)) {
    lines = c(lines, paste0("\\begin{", config$tabularEnvironment, "}{", alignment, "}"))
  } else {
    lines = c(lines, paste0("\\begin{", config$tabularEnvironment, "}{",
      config$width, "}{", alignment, "}"))
  }
  ## A longtable caption belongs inside the environment, not in a table float.
  if (isLongtable && !is.null(x$table$caption) && config$captionPosition == "top") {
    lines = c(lines, paste0("\\caption{", config$sanitizeText(x$table$caption), "} ", "\\\\"))
  }
  if (isLongtable && !is.null(x$table$label) && config$captionPosition == "top") {
    lines = c(lines, paste0("\\label{", config$sanitizeText(x$table$label), "}"))
  }
  if (-1L %in% x$table$rules$positions) {
    lines = c(lines, .xtraLatexRule(-1L, nrow(x$data), x$table$rules$style))
  }
  lines = c(lines, .xtraLatexHeadingRows(x, "before", config))
  if (x$table$includeColumnNames) {
    headings = .xtraFormatLatexColumnNames(x, config)
    if (x$table$rotateColumnNames) headings = paste0("\\begin{sideways}", headings, "\\end{sideways}")
    if (x$table$includeRowNames) {
      headings = c(.xtraFormatLatexRowNameLabel(x, config), headings)
    }
    lines = c(lines, paste0("  ", paste(headings, collapse = " & "), " \\\\"))
  }
  lines = c(lines, .xtraLatexHeadingRows(x, "after", config))
  hasHeadingRegion = x$table$includeColumnNames || length(x$table$headingRows) > 0L
  ## Boundary zero follows the heading region and is omitted when no headings exist.
  if (hasHeadingRegion && 0L %in% x$table$rules$positions) {
    lines = c(lines, .xtraLatexRule(0L, nrow(x$data), x$table$rules$style))
  }
  if (identical(config$tabularEnvironment, "longtable") &&
      isTRUE(config$longtableContinuation$enabled)) {
    displayedColumns = ncol(x$data) + as.integer(x$table$includeRowNames)
    lines = c(
      lines,
      "\\endhead",
      "  \\hline",
      paste0("  \\multicolumn{", displayedColumns, "}{l}{\\footnotesize ",
        config$sanitizeText(config$longtableContinuation$text), "} \\\\"),
      "\\endfoot",
      "\\endlastfoot"
    )
  }
  for (i in seq_len(nrow(x$data))) {
    row = cells[i, , drop = TRUE]
    if (x$table$includeRowNames) {
      rowName = config$sanitizeRowNames(rownames(x$data)[i])
      if (x$table$rotateRowNames) rowName = paste0("\\begin{sideways}", rowName, "\\end{sideways}")
      row = c(rowName, row)
    }
    lines = c(lines, paste0("  ", paste(row, collapse = " & "), " \\\\"))
    if (i %in% x$table$rules$positions) {
      lines = c(lines, .xtraLatexRule(i, nrow(x$data), x$table$rules$style))
    }
  }
  if (isLongtable && !is.null(x$table$caption) && config$captionPosition == "bottom") {
    lines = c(lines, paste0("\\caption{", config$sanitizeText(x$table$caption), "} ", "\\\\"))
  }
  if (isLongtable && !is.null(x$table$label) && config$captionPosition == "bottom") {
    lines = c(lines, paste0("\\label{", config$sanitizeText(x$table$label), "}"))
  }
  lines = c(lines, paste0("\\end{", config$tabularEnvironment, "}"))
  if (!is.null(config$scalebox)) {
    lines = c(lines, "}")
  }

  if (!isLongtable && !is.null(x$table$caption) && config$captionPosition == "bottom") {
    lines = c(lines, paste0("\\caption{", config$sanitizeText(x$table$caption), "}"))
  }
  if (!isLongtable && !is.null(x$table$label) && config$captionPosition == "bottom") {
    lines = c(lines, paste0("\\label{", config$sanitizeText(x$table$label), "}"))
  }
  lines = c(lines, .xtraLatexTableNotes(x, config, "below"))
  if (hasTableCommands) {
    lines = c(lines, "\\endgroup")
  }
  if (config$floating) {
    if (!is.null(config$environments)) {
      for (environment in rev(config$environments)) {
        if (environment != "" && environment != "center") lines = c(lines, paste0("\\end{", environment, "}"))
      }
    }
    lines = c(lines, paste0("\\end{", config$floatingEnvironment, "}"))
  }
  ## Return
  structure(
    paste(lines, collapse = "\n"),
    class = c("xtra_table_latex", "character")
  )
}

#' Print an xtra table
#'
#' Selects the configured output renderer and prints its classed rendered
#' result through \code{render()}. In knitr documents it emits the native
#' table. The individual renderers remain side-effect free.
#'
#' @param x An \code{xtra_table} object.
#' @param ... Arguments passed to the selected backend.
#' @param format Output format: \code{NULL} for document detection, or
#'   \code{"latex"}, \code{"html"}, or \code{"docx"}. Outside knitting,
#'   \code{getOption("xtra_table.output", "latex")} selects the default.
#'
#' @return The original \code{xtra_table} object, invisibly.
#'
#' @examples
#' oldOption = getOption("xtra_table.output")
#' options(xtra_table.output = "latex")
#' xtra_table(data.frame(value = 1:2))
#' options(xtra_table.output = oldOption)
#'
#' @export
print.xtra_table = function(x, ..., format = NULL) {
  print(render(x, format = format, ...))

  ## Return
  invisible(x)
}

#' Print rendered xtra table output
#'
#' @param x A rendered xtra table character value.
#' @param ... Additional arguments, currently unused.
#' @return \code{x}, invisibly.
#' @keywords internal
#' @export
print.xtra_table_latex = function(x, ...) {
  cat(unclass(x), "\n", sep = "")
  invisible(x)
}

#' @rdname print.xtra_table_latex
#' @export
print.xtra_table_html = function(x, ...) {
  cat(unclass(x), "\n", sep = "")
  invisible(x)
}


#' Format xtra table column names for LaTeX
#'
#' Applies safe column-name sanitisation by default while rendering selected
#' statistical probability headings as deliberate inline mathematics.
#'
#' @param x A validated \code{xtra_table} object.
#' @param config Resolved LaTeX renderer configuration.
#'
#' @return A character vector of rendered LaTeX column headings.
#'
#' @keywords internal
.xtraFormatLatexColumnNames = function(x, config) {
  labels = .xtraResolveColumnLabels(x)
  headings = vapply(
    labels,
    function(label) {
      if (.xtraIsCompleteInlineMath(label)) {
        label
      } else {
        config$sanitizeColumnNames(label)
      }
    },
    character(1),
    USE.NAMES = FALSE
  )
  mathematical = attr(x, "mathematicalColumnNames", exact = TRUE)
  if (is.null(mathematical)) {
    mathematical = integer()
  }

  if (length(mathematical) > 0L) {
    unchanged = labels[mathematical] == colnames(x$data)[mathematical]
    mathematical = mathematical[unchanged]
  }
  if (length(mathematical) > 0L) {
    semantic = colnames(x$data)[mathematical]
    expression = sub("^Pr\\((.*)\\)$", "\\1", semantic)
    expression[expression == ">Chi"] = ">\\mathrm{Chi}"
    headings[mathematical] = paste0("$\\Pr(", expression, ")$")
  }

  ## Return
  headings
}

#' Resolve renderer-independent alignment for an xtra table
#'
#' Resolves explicit or inferred semantic alignment to a complete displayed
#' column vector, including the optional row-name column.
#'
#' @param x A validated \code{xtra_table} object.
#'
#' @return A character vector containing \code{"left"}, \code{"center"},
#'   or \code{"right"} for every displayed column.
#'
#' @keywords internal
.xtraResolveAlignment = function(x) {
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
    rowNameAlignment = attr(
      x$format$alignment,
      "rowNameAlignment",
      exact = TRUE
    )
    if (is.null(rowNameAlignment)) {
      rowNameAlignment = "left"
    }
    alignment = c(rowNameAlignment, alignment)
  }

  ## Return
  unname(alignment)
}

#' Resolve LaTeX alignment for an xtra table
#'
#' Maps renderer-independent semantic alignment to LaTeX tabular codes.
#'
#' @param x A validated \code{xtra_table} object.
#'
#' @return A character vector of LaTeX alignment codes.
#'
#' @keywords internal
.xtraResolveLatexAlignment = function(x) {
  codes = c(left = "l", center = "c", right = "r")

  ## Return
  unname(codes[.xtraResolveAlignment(x)])
}

#' Format xtra table cells independently of the renderer
#'
#' Applies the shared display, digits, and missing-value state before any
#' renderer-specific exponent conversion, sanitisation, or escaping.
#'
#' @param x A validated \code{xtra_table} object.
#'
#' @return A character matrix with one row and column per source-data cell.
#'
#' @keywords internal
.xtraFormatCells = function(x) {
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
    digits = if (is.null(x$format$digits)) {
      rep(2L, length(column))
    } else if (is.matrix(x$format$digits)) {
      x$format$digits[, j]
    } else {
      rep(x$format$digits[j], length(column))
    }

    result[, j] = vapply(
      seq_along(column),
      function(i) {
        if (is.na(column[i])) {
          x$format$missingValue
        } else {
          .xtraFormatValue(column[i], display, digits[i])
        }
      },
      character(1)
    )
  }

  ## Return
  result
}

#' Format one xtra table value independently of the renderer
#'
#' @param value A single non-missing source value.
#' @param display A validated renderer-independent display category.
#' @param digits A validated non-negative integer.
#'
#' @return A single unescaped character value.
#'
#' @keywords internal
.xtraFormatValue = function(value, display, digits) {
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

#' Format xtra table cells for LaTeX
#'
#' Applies renderer-specific exponent conversion and sanitisation to the shared
#' raw formatted cell matrix.
#'
#' @param x A validated \code{xtra_table} object.
#' @param config A resolved LaTeX renderer configuration.
#'
#' @return A character matrix with one row and column per source-data cell.
#'
#' @keywords internal
.xtraFormatLatexCells = function(x, config = .xtraResolveLatexConfiguration(x)) {
  result = .xtraFormatCells(x)

  for (j in seq_len(ncol(result))) {
    result[, j] = .xtraApplyMathStyleExponents(
      result[, j],
      config$mathStyleExponents,
      config$sanitizeText
    )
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
      ">" = "$>$",
      "<" = "$<$",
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

#' Render, print, or write an xtra table
#'
#' These convenience operations keep side effects separate from the pure
#' renderers. \code{render_table()} returns the backend value directly for
#' compatibility, \code{print_xtra_table()} optionally prints it, and
#' \code{write_xtra_table()} writes text or an editable Word document.
#'
#' @param x An \code{xtra_table} object.
#' @param format \code{"latex"}, \code{"html"}, or \code{"docx"}.
#'   For printing and writing, \code{NULL} selects automatically as in \code{render()}.
#' @param ... Arguments passed to the selected backend.
#' @param printResults Whether \code{print_xtra_table()} writes to standard
#'   output.
#' @param file A file path.
#' @param append Whether to append to an existing text file. Word output
#'   cannot be appended.
#'
#' @return \code{render_table()} and \code{print_xtra_table()} return the
#'   backend value (classed text or a \code{flextable}), invisibly for
#'   \code{print_xtra_table()}.
#'   \code{write_xtra_table()} returns the normalised file path invisibly.
#'
#' @examples
#' table = xtra_table(data.frame(x = 1:2))
#' output = print_xtra_table(table, printResults = FALSE)
#' tempfile = tempfile(fileext = ".tex")
#' write_xtra_table(table, tempfile)
#'
#' @export
render_table = function(x, format = c("latex", "html", "docx"), ...) {
  rendered = render(x, format = match.arg(format), ...)$value
  ## Return
  rendered
}

#' @rdname render_table
#' @export
print_xtra_table = function(
    x, format = NULL, printResults = TRUE, ...) {
  if (!is.logical(printResults) || length(printResults) != 1L ||
      is.na(printResults)) {
    stop("printResults must be a single non-missing logical value.", call. = FALSE)
  }
  rendered = render(x, format = format, ...)
  if (printResults) {
    print(rendered)
  }
  ## Return
  invisible(rendered$value)
}

#' @rdname render_table
#' @export
write_xtra_table = function(
    x, file, format = NULL, append = FALSE, ...) {
  if (!is.character(file) || length(file) != 1L || is.na(file) || !nzchar(file)) {
    stop("file must be a single non-empty character path.", call. = FALSE)
  }
  if (!is.logical(append) || length(append) != 1L || is.na(append)) {
    stop("append must be a single non-missing logical value.", call. = FALSE)
  }
  rendered = render(x, format = format, ...)
  if (rendered$format == "docx") {
    if (append) stop("Appending to a Word document is not supported.", call. = FALSE)
    flextable::save_as_docx(rendered$value, path = file)
  } else {
    cat(rendered$value, "\n", file = file, append = append, sep = "")
  }
  ## Return
  invisible(normalizePath(file, mustWork = TRUE))
}

#' Return xtra table LaTeX with a Latex class
#'
#' @param x An \code{xtra_table} object.
#' @return A character value of class \code{"Latex"}.
#' @examples
#' result = as_latex(xtra_table(data.frame(x = 1:2)))
#' class(result)
#' @export
as_latex = function(x) {
  ## Return
  structure(unclass(render_latex(x)), class = c("Latex", "character"))
}

#' Configure HTML exponent formatting
#'
#' Converts values formatted in exponential notation to a multiplication sign,
#' power of ten, and Unicode superscript exponent. This avoids requiring MathJax
#' inside generated HTML table cells.
#'
#' @param x An \code{xtra_table} object.
#' @param style Either \code{"off"} or \code{"UTF-8"}.
#' @return A modified \code{xtra_table} object.
#' @examples
#' table = xtra_table(data.frame(value = c(1.2e-5, 3.4e6))) |>
#'   set_display("exponential") |>
#'   set_html_math_style_exponents("UTF-8")
#' cat(render_html(table))
#' @export
set_html_math_style_exponents = function(
    x, style = c("off", "UTF-8")) {
  .xtraValidateObject(x)
  style = match.arg(style)
  x$renderers$html$mathStyleExponents = style

  ## Return
  x
}

#' Set an HTML column specification
#'
#' Interprets the portable \code{l}, \code{c}, \code{r}, and \code{|} subset
#' of LaTeX tabular column specifications for HTML output.
#' @param x An \code{xtra_table} object.
#' @param specification \code{NULL}, or one specification with one alignment
#'   letter per displayed column and optional vertical bars. When row names are
#'   included, the first letter configures the row-name column.
#' @return A modified \code{xtra_table} object.
#' @examples
#' xtra_table(data.frame(a = 1, b = 2, c = 3)) |>
#'   omit_row_names() |>
#'   set_html_column_specification("l|c|r")
#' @export
set_html_column_specification = function(x, specification = NULL) {
  .xtraValidateObject(x)
  if (is.null(specification)) {
    x$renderers$html["columnSpecification"] = list(NULL)
  } else {
    valid = is.character(specification) && length(specification) == 1L &&
      !is.na(specification) && nzchar(specification) &&
      grepl("^\\|?[lcr](\\|?[lcr])*\\|?$", specification)
    codes = if (valid) strsplit(gsub("|", "", specification, fixed = TRUE), "", fixed = TRUE)[[1]] else character()
    displayedColumns = ncol(x$data) + as.integer(x$table$includeRowNames)
    if (!valid || length(codes) != displayedColumns) {
      stop(
        paste0(
          "specification must contain one l, c, or r code per displayed ",
          "column, including the row-name column when row names are shown, ",
          "with optional vertical bars."
        ),
        call. = FALSE
      )
    }
    pieces = strsplit(specification, "", fixed = TRUE)[[1]]
    codePositions = which(pieces %in% c("l", "c", "r"))
    leftRules = which(vapply(codePositions, function(i) i > 1L && pieces[i - 1L] == "|", logical(1)))
    x$renderers$html$columnSpecification = list(
      alignment = unname(c(l = "left", c = "center", r = "right")[codes]),
      leftRules = as.integer(leftRules),
      rightRule = pieces[[length(pieces)]] == "|"
    )
  }
  .xtraValidateObject(x)
  ## Return
  x
}

#' Attach custom CSS to an HTML table
#'
#' Stores arbitrary CSS text and emits it immediately before the rendered table.
#' Use a table label or class to scope selectors.
#' @param x An \code{xtra_table} object.
#' @param css \code{NULL}, or one non-empty character value containing CSS.
#' @return A modified \code{xtra_table} object.
#' @examples
#' xtra_table(data.frame(a = 1:2)) |>
#'   set_label("plain") |>
#'   set_html_css("#plain th { font-weight: normal; }")
#' @export
set_html_css = function(x, css = NULL) {
  .xtraValidateObject(x)
  if (!is.null(css) && (!is.character(css) || length(css) != 1L || is.na(css) || !nzchar(css))) {
    stop("css must be NULL or a single non-empty character value.", call. = FALSE)
  }
  x$renderers$html["css"] = list(css)
  .xtraValidateObject(x)
  ## Return
  x
}

#' Set structured HTML table attributes
#'
#' Sets escaped attributes on the opening HTML table element produced by
#' \code{render_html()}. The table \code{id} remains controlled by
#' \code{set_label()} and cannot be supplied here.
#'
#' @param x An \code{xtra_table} object.
#' @param attributes A named character vector of HTML attribute values, or
#'   \code{NULL} to remove all configured attributes. Attribute names must be
#'   unique valid HTML-style names and must not be \code{id}.
#'
#' @return The modified \code{xtra_table} object.
#'
#' @examples
#' table = xtra_table(data.frame(x = 1:2)) |>
#'   set_html_table_attributes(c(
#'     class = "results",
#'     `aria-label` = "Regression results"
#'   ))
#'
#' render_html(table)
#'
#' @export
set_html_table_attributes = function(x, attributes = NULL) {
  .xtraValidateObject(x)
  if (!is.null(attributes)) {
    valid = is.character(attributes) &&
      !is.null(names(attributes)) &&
      length(attributes) > 0L &&
      !anyNA(attributes) &&
      !anyNA(names(attributes)) &&
      all(nzchar(names(attributes))) &&
      !anyDuplicated(names(attributes)) &&
      all(grepl("^[A-Za-z_:][A-Za-z0-9_.:-]*$", names(attributes)))
    if (!valid) {
      stop(
        "attributes must be NULL or a named character vector with unique valid names.",
        call. = FALSE
      )
    }
    if (any(tolower(names(attributes)) == "id")) {
      stop("Use set_label() to configure the HTML table id.", call. = FALSE)
    }
  }
  x$renderers$html["tableAttributes"] = list(attributes)
  .xtraValidateObject(x)
  ## Return
  x
}

#' Render an HTML opening table tag
#' @param x A validated \code{xtra_table} object.
#' @return A single opening HTML table tag.
#' @keywords internal
.xtraHtmlTableTag = function(x) {
  attributes = character()
  if (!is.null(x$table$label)) {
    attributes = c(id = x$table$label)
  }
  if (!is.null(x$renderers$html$tableAttributes)) {
    attributes = c(attributes, x$renderers$html$tableAttributes)
  }
  if (length(attributes) == 0L) {
    ## Return
    "<table>"
  } else {
    rendered = paste0(
      names(attributes), "=\"", .xtraEscapeHtml(attributes), "\""
    )
    ## Return
    paste0("<table ", paste(rendered, collapse = " "), ">")
  }
}

#' Render structured HTML heading rows
#' @param x A validated \code{xtra_table} object.
#' @param position Heading-row position.
#' @return Character vector of rendered HTML lines.
#' @keywords internal
.xtraHtmlHeadingRows = function(x, position) {
  rows = x$table$headingRows[vapply(x$table$headingRows, function(row) {
    row$position == position
  }, logical(1))]
  result = character()
  for (row in rows) {
    result = c(result, "    <tr class=\"xtra-heading-row\">")
    for (i in seq_along(row$labels)) {
      result = c(result, paste0(
        "      <th scope=\"colgroup\" colspan=\"", row$spans[i],
        "\" style=\"text-align: center;\">",
        .xtraEscapeHtmlText(row$labels[i]), "</th>"
      ))
    }
    result = c(result, "    </tr>")
  }
  ## Return
  result
}

#' Render configured table notes as HTML
#'
#' @param x A validated \code{xtra_table} object.
#' @param position Note position to render.
#'
#' @return A character vector containing structured note elements.
#'
#' @keywords internal
.xtraHtmlTableNotes = function(x, position) {
  notes = x$table$notes[vapply(x$table$notes, function(note) {
    identical(note$position, position)
  }, logical(1))]
  lines = character()
  for (note in notes) {
    marker = if (is.null(note$marker)) {
      ""
    } else {
      paste0(
        "<span class=\"xtra-table-note-marker\">",
        .xtraEscapeHtmlText(note$marker),
        "</span> "
      )
    }
    lines = c(
      lines,
      paste0(
        "    <div class=\"xtra-table-note\">", marker,
        "<span class=\"xtra-table-note-text\">",
        .xtraEscapeHtmlText(note$text),
        "</span></div>"
      )
    )
  }

  ## Return
  lines
}

#' Render an xtra table as HTML
#'
#' Renders a validated \code{xtra_table} object as a deterministic HTML table
#' fragment. Rendering is side-effect free: the result is returned and is
#' neither printed nor written to a file.
#'
#' @param x An \code{xtra_table} object.
#'
#' @return A single character value of class \code{"xtra_table_html"}
#'   containing the rendered HTML table.
#'
#' @details
#' The initial renderer supports the current renderer-independent table and
#' formatting state. It includes row and column names according to the logical
#' table state, applies alignment, digits, display, and missing-value settings,
#' and emits caption and label metadata when present. Column headings are
#' emitted as scoped column headers, structured spanning headings as column
#' groups, and included row names as scoped row headers. Ordinary column
#' headings and body cells share the resolved column alignment, emitted with
#' CSS \code{text-align} declarations rather than obsolete HTML \code{align}
#' attributes. Structured spanning headings remain centred by default.
#'
#' Structured attributes for the opening table element may be configured with
#' \code{set_html_table_attributes()}. Attribute names are validated and values
#' are escaped. The table \code{id} remains controlled by \code{set_label()}.
#' Text and attribute values are escaped for ordinary HTML table use.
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
#' print(html)
#'
#' @export
render_html = function(x) {
  .xtraValidateObject(x)
  alignment = .xtraResolveHtmlAlignment(x)
  cells = .xtraFormatHtmlCells(x)
  tableTag = .xtraHtmlTableTag(x)
  ruleClasses = character()
  defaultRules = identical(
    x$table$rules,
    list(positions = c(-1L, 0L, nrow(x$data)), style = "standard")
  )
  if (!defaultRules && -1L %in% x$table$rules$positions) {
    ruleClasses = c(ruleClasses, "xtra-rule-top")
  }
  if (!defaultRules && 0L %in% x$table$rules$positions) {
    ruleClasses = c(ruleClasses, "xtra-rule-heading-bottom")
  }
  if (!identical(x$table$rules$style, "standard")) {
    ruleClasses = c(ruleClasses, paste0("xtra-rules-", x$table$rules$style))
  }
  if (length(ruleClasses) > 0L) {
    classText = paste(ruleClasses, collapse = " ")
    if (grepl(" class=\"", tableTag, fixed = TRUE)) {
      tableTag = sub(" class=\"", paste0(" class=\"", classText, " "),
        tableTag, fixed = TRUE)
    } else {
      tableTag = sub(">", paste0(" class=\"", classText, "\">"),
        tableTag, fixed = TRUE)
    }
  }
  hasNotes = length(x$table$notes) > 0L
  lines = if (is.null(x$renderers$html$css)) {
    if (hasNotes) c("<div class=\"xtra-table-container\">", tableTag) else tableTag
  } else {
    c(
      "<style>", x$renderers$html$css, "</style>",
      if (hasNotes) "<div class=\"xtra-table-container\">" else character(),
      tableTag
    )
  }
  if (hasNotes) {
    aboveNotes = .xtraHtmlTableNotes(x, "above")
    if (length(aboveNotes) > 0L) {
      tablePosition = match(tableTag, lines, nomatch = 0L)
      lines = append(
        lines,
        c(
          "  <div class=\"xtra-table-notes xtra-table-notes-above\">",
          aboveNotes,
          "  </div>"
        ),
        after = tablePosition - 1L
      )
    }
  }
  if (!is.null(x$table$caption)) lines = c(lines, paste0("  <caption>", .xtraEscapeHtml(x$table$caption), "</caption>"))

  if (x$table$includeColumnNames || length(x$table$headingRows) > 0L) {
    lines = c(lines, "  <thead>", .xtraHtmlHeadingRows(x, "before"))
    if (x$table$includeColumnNames) {
      headings = .xtraResolveColumnLabels(x)
      if (x$table$includeRowNames) {
        rowNameHeading = x$table$rowNameLabel
        if (is.null(rowNameHeading)) rowNameHeading = ""
        headings = c(rowNameHeading, headings)
      }
      lines = c(lines, "    <tr>")
      for (j in seq_along(headings)) {
        displayedColumn = j
        classes = character()
        if (x$table$rotateColumnNames) classes = c(classes, "xtra-rotated")
        boundary = .xtraHtmlColumnClasses(x, displayedColumn)
        classes = c(classes, boundary)
        classText = if (length(classes) == 0L) "" else
          paste0(" class=\"", paste(classes, collapse = " "), "\"")
        lines = c(lines, paste0(
          "      <th scope=\"col\"", classText,
          " style=\"text-align: ", alignment[j], ";\">",
          .xtraEscapeHtmlText(headings[j]), "</th>"
        ))
      }
      lines = c(lines, "    </tr>")
    }
    lines = c(lines, .xtraHtmlHeadingRows(x, "after"), "  </thead>")
  }

  lines = c(lines, "  <tbody>")
  for (i in seq_len(nrow(x$data))) {
    row = cells[i, , drop = TRUE]
    rowAlignment = alignment
    if (x$table$includeRowNames) row = c(.xtraEscapeHtml(rownames(x$data)[i]), row)
    rowClass = if (!defaultRules && i %in% x$table$rules$positions) {
      " class=\"xtra-rule-after\""
    } else {
      ""
    }
    lines = c(lines, paste0("    <tr", rowClass, ">"))
    for (j in seq_along(row)) {
      isRowHeading = j == 1L && x$table$includeRowNames
      boundary = .xtraHtmlColumnClasses(x, j)
      cellClasses = c(
        if (isRowHeading && x$table$rotateRowNames) "xtra-rotated" else character(),
        boundary
      )
      classText = if (length(cellClasses) == 0L) "" else
        paste0(" class=\"", paste(cellClasses, collapse = " "), "\"")
      if (isRowHeading) {
        lines = c(lines, paste0(
          "      <th scope=\"row\"", classText, " style=\"text-align: ",
          rowAlignment[j], ";\">", row[j], "</th>"
        ))
      } else {
        cellClasses = boundary
        classText = if (length(cellClasses) == 0L) "" else
          paste0(" class=\"", paste(cellClasses, collapse = " "), "\"")
        lines = c(lines, paste0(
          "      <td", classText, " style=\"text-align: ",
          rowAlignment[j], ";\">", row[j], "</td>"
        ))
      }
    }
    lines = c(lines, "    </tr>")
  }
  lines = c(lines, "  </tbody>", "</table>")
  if (hasNotes) {
    belowNotes = .xtraHtmlTableNotes(x, "below")
    if (length(belowNotes) > 0L) {
      lines = c(
        lines,
        "  <div class=\"xtra-table-notes xtra-table-notes-below\">",
        belowNotes,
        "  </div>"
      )
    }
    lines = c(lines, "</div>")
  }
  ## Return
  structure(
    paste(lines, collapse = "\n"),
    class = c("xtra_table_html", "character")
  )
}

#' Render HTML classes for a configured data-column boundary
#' @param x A validated \code{xtra_table} object.
#' @param column A displayed-column index.
#' @return An empty string or a class attribute fragment.
#' @keywords internal
.xtraHtmlColumnClasses = function(x, column) {
  specification = x$renderers$html$columnSpecification
  if (is.null(specification) || column < 1L) {
    ## Return
    character()
  }
  classes = character()
  if (column %in% specification$leftRules) {
    classes = c(classes, "xtra-rule-left")
  }
  displayedColumns = ncol(x$data) + as.integer(x$table$includeRowNames)
  if (isTRUE(specification$rightRule) && column == displayedColumns) {
    classes = c(classes, "xtra-rule-right")
  }
  ## Return
  classes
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
  if (is.null(x$renderers$html$columnSpecification)) {
    alignment = .xtraResolveAlignment(x)
  } else {
    alignment = x$renderers$html$columnSpecification$alignment
  }

  ## Return
  unname(alignment)
}

#' Format xtra table cells for HTML
#'
#' Applies renderer-specific exponent conversion and escaping to the shared raw
#' formatted cell matrix.
#'
#' @param x A validated \code{xtra_table} object.
#'
#' @return A character matrix with one row and column per source-data cell.
#'
#' @keywords internal
.xtraFormatHtmlCells = function(x) {
  result = .xtraFormatCells(x)
  exponentStyle = if (is.null(x$renderers$html$mathStyleExponents)) {
    "off"
  } else {
    x$renderers$html$mathStyleExponents
  }

  for (j in seq_len(ncol(result))) {
    formatted = result[, j]
    if (identical(exponentStyle, "UTF-8")) {
      formatted = .xtraApplyMathStyleExponents(
        formatted, "UTF-8", identity
      )
    }
    result[, j] = .xtraEscapeHtmlText(formatted)
  }

  ## Return
  result
}

#' Test whether text is one complete inline mathematical fragment
#'
#' @param value A single character value.
#'
#' @return A single logical value.
#'
#' @keywords internal
.xtraIsCompleteInlineMath = function(value) {
  value = as.character(value)
  isDollarMath = nchar(value, type = "chars") >= 3L &&
    startsWith(value, "$") &&
    endsWith(value, "$") &&
    !grepl("$", substr(value, 2L, nchar(value) - 1L), fixed = TRUE)
  isParenthesisedMath = nchar(value, type = "chars") >= 5L &&
    startsWith(value, "\\(") &&
    endsWith(value, "\\)")

  ## Return
  isDollarMath || isParenthesisedMath
}

#' Escape ordinary HTML text while preserving complete math fragments
#'
#' @param x A character vector.
#'
#' @return A character vector suitable for HTML text nodes.
#'
#' @keywords internal
.xtraEscapeHtmlText = function(x) {
  escapeOne = function(value) {
    value = as.character(value)
    if (.xtraIsCompleteInlineMath(value)) {
      characters = strsplit(value, "", fixed = TRUE)[[1]]
      escaped = character()
      for (i in seq_along(characters)) {
        currentCharacter = characters[i]
        if (currentCharacter == "<") {
          escaped = c(escaped, "\\lt{}")
        } else if (currentCharacter == ">") {
          escaped = c(escaped, "\\gt{}")
        } else if (currentCharacter == "&" &&
                   (i == 1L || characters[i - 1L] != "\\")) {
          escaped = c(escaped, "\\&")
        } else {
          escaped = c(escaped, currentCharacter)
        }
      }
      result = paste0(escaped, collapse = "")
    } else {
      result = .xtraEscapeHtml(value)
    }

    ## Return
    result
  }

  ## Return
  vapply(x, escapeOne, character(1), USE.NAMES = FALSE)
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
