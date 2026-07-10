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
    is.null(x$format$alignment) &&
    is.null(x$format$digits) &&
    is.null(x$format$display) &&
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
