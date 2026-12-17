#' Coerce an object to an xtra table
#'
#' @param x An object to convert.
#' @param ... Arguments passed to the constructor by the default method.
#' @return An object of class \code{xtra_table}.
#' @export
as.xtra_table = function(x, ...) UseMethod("as.xtra_table")

#' @rdname as.xtra_table
#' @export
as.xtra_table.default = function(x, ...) xtra_table(x, ...)

#' @rdname as.xtra_table
#' @export
as.xtra_table.xtra_table = function(x, ...) {
  .xtraValidateObject(x)
  x
}

#' @rdname as.xtra_table
#' @export
as.xtra_table.xtable = function(x, ...) {
  data = as.data.frame(x)
  class(data) = "data.frame"
  # Classic formatting attributes belong to the new table, not its data.
  for (name in c("align", "digits", "display", "caption", "label")) attr(data, name) = NULL
  table = xtra_table(data)
  digits = attr(x, "digits", exact = TRUE)
  display = attr(x, "display", exact = TRUE)
  if (is.matrix(digits)) digits = digits[, -1L, drop = FALSE]
  # Negative classic digits select scientific notation. A column-wide
  # setting is portable; mixed signs within a column cannot be represented.
  dataDigits = if (is.matrix(digits)) digits else digits[-1L]
  if (!is.null(digits) && any(digits < 0)) {
    negative = if (is.matrix(dataDigits)) {
      mixed = apply(dataDigits < 0, 2, function(column) any(column) && !all(column))
      if (any(mixed)) {
        stop("Mixed scientific and fixed digits within a column cannot be converted.", call. = FALSE)
      }
      colSums(dataDigits < 0) > 0L
    } else dataDigits < 0
    display[which(negative) + 1L] = "e"
    digits = abs(digits)
  }
  table = format_digits(table, digits)
  table = set_display(table, display)
  alignment = attr(x, "align", exact = TRUE)
  if (!is.null(alignment)) {
    specification = paste0(alignment, collapse = "")
    if (grepl("^[lcr|]+$", specification)) {
      table = set_column_specification(table, specification)
      table = set_alignment(table, unname(c(l = "left", c = "center", r = "right")[
        strsplit(gsub("|", "", specification, fixed = TRUE), "", fixed = TRUE)[[1]]]))
    } else {
      table = set_latex_alignment(table, specification)
      warning("LaTeX-specific alignment is retained for LaTeX; other formats use inferred alignment.", call. = FALSE)
    }
  }
  caption = attr(x, "caption", exact = TRUE)
  if (length(caption) > 1L) {
    warning("The full caption is retained; xtra_table has no short-caption setting.", call. = FALSE)
    caption = caption[[1L]]
  }
  table = set_caption(table, caption)
  table = set_label(table, attr(x, "label", exact = TRUE))
  table
}

.xtraZooSpecification = function(x) {
  if (!requireNamespace("zoo", quietly = TRUE)) {
    stop("Install the zoo package to construct a table from a zoo series.", call. = FALSE)
  }
  values = zoo::coredata(x)
  if (is.null(dim(values))) {
    data = data.frame(Value = values, check.names = FALSE)
  } else {
    data = data.frame(values, check.names = FALSE)
  }
  # Preserve the actual index: irregular dates must not become padded ts rows.
  rownames(data) = as.character(zoo::index(x))
  list(data = data, alignment = NULL, digits = NULL, display = NULL,
    table = NULL, mathematicalColumnNames = integer())
}

.xtraCoxphSpecification = function(x) {
  beta = x$coef
  se = sqrt(diag(x$var))
  data = data.frame(beta, exp(beta), se, beta / se,
    1 - stats::pchisq((beta / se)^2, 1), check.names = FALSE)
  names(data) = c("coef", "exp(coef)",
    if (is.null(x$naive.var)) "se(coef)" else "robust se", "z", "p")
  rownames(data) = names(beta)
  list(data = data, alignment = NULL, digits = rep(2L, ncol(data)),
    display = rep("fixed", ncol(data)), table = NULL,
    mathematicalColumnNames = integer())
}
