#' Render an xtra table in the requested document format
#'
#' @param x An \code{xtra_table} object.
#' @param format \code{NULL} for automatic selection, or \code{"latex"},
#'   \code{"html"}, or \code{"docx"}. Explicit choices take precedence over
#'   the document target, then \code{getOption("xtra_table.output", "latex")}.
#' @param ... Arguments passed to the selected backend, such as
#'   \code{max_width} for Word.
#' @return An \code{xtra_table_rendered} object with \code{format} and
#'   \code{value} components. The value is classed text for LaTeX/HTML and a
#'   \code{flextable} for Word. Rendering does not print or save the result.
#' @export
render = function(x, format = NULL, ...) UseMethod("render")

#' @rdname render
#' @export
render.xtra_table = function(x, format = NULL, ...) {
  .xtraValidateObject(x)
  format = .xtraOutputFormat(format)
  backend = switch(format, latex = render_latex, html = render_html, docx = render_docx)
  structure(list(format = format, value = backend(x, ...)), class = "xtra_table_rendered")
}

.xtraOutputFormat = function(format = NULL) {
  if (is.null(format) && isTRUE(getOption("knitr.in.progress")) &&
      requireNamespace("knitr", quietly = TRUE)) {
    format = if (knitr::pandoc_to("docx")) {
      "docx"
    } else if (knitr::is_latex_output()) {
      "latex"
    } else if (knitr::is_html_output()) {
      "html"
    } else {
      target = knitr::pandoc_to()
      if (is.null(target) || !length(target)) target = knitr::opts_knit$get("out.format")
      stop("Unsupported document output format: ", paste(target, collapse = ", "),
        ". Specify format = 'latex', 'html', or 'docx' explicitly.", call. = FALSE)
    }
  }
  if (is.null(format)) format = getOption("xtra_table.output", "latex")
  if (!is.character(format) || length(format) != 1L || is.na(format)) {
    stop("format must be NULL or a single non-missing character value.", call. = FALSE)
  }
  match.arg(format, c("latex", "html", "docx"))
}

#' @rdname render
#' @export
print.xtra_table_rendered = function(x, ...) {
  if (isTRUE(getOption("knitr.in.progress")) && requireNamespace("knitr", quietly = TRUE)) {
    output = knitr::knit_print(x, ...)
    metadata = attr(output, "knit_meta", exact = TRUE)
    if (length(metadata)) knitr::knit_meta_add(metadata)
    .xtraEmitKnitOutput(output)
  } else if (x$format == "docx") {
    cat("Rendered xtra_table for Word.\n",
      "Use write_xtra_table(tbl, file, format = 'docx') to save a document,\n",
      "or render_docx(tbl) to work directly with the flextable.\n", sep = "")
  } else {
    print(x$value)
  }
  invisible(x)
}

.xtraEmitKnitOutput = function(output) {
  if (identical(knitr::opts_current$get("results"), "hide")) return(invisible(NULL))
  # print() is also called inside loops, where knitr cannot see a returned
  # knit_asis value. Emit a placeholder and let the public output hook expand
  # it as raw output. Other console output retains the caller's original hook.
  previous = knitr::knit_hooks$get("output")
  pending = attr(previous, "xtra_table_pending", exact = TRUE)
  if (is.null(pending)) {
    pending = new.env(parent = emptyenv())
    hook = function(text, options) {
      lines = strsplit(text, "\n", fixed = TRUE)[[1]]
      result = character()
      ordinary = character()
      for (line in lines) {
        keys = ls(pending, all.names = TRUE)
        matches = keys[vapply(keys, function(key) grepl(key, line, fixed = TRUE), logical(1))]
        if (length(matches) == 0L) {
          ordinary = c(ordinary, line)
          next
        }
        if (length(ordinary)) {
          result = c(result, previous(paste0(paste(ordinary, collapse = "\n"), "\n"), options))
          ordinary = character()
        }
        rawOptions = options
        rawOptions$results = "asis"
        for (key in matches) {
          result = c(result, previous(paste0("\n\n", pending[[key]], "\n\n"), rawOptions))
          rm(list = key, envir = pending)
        }
      }
      if (length(ordinary)) {
        result = c(result, previous(paste0(paste(ordinary, collapse = "\n"), "\n"), options))
      }
      if (!length(ls(pending, all.names = TRUE))) knitr::knit_hooks$set(output = previous)
      paste(result, collapse = "")
    }
    attr(hook, "xtra_table_pending") = pending
    knitr::knit_hooks$set(output = hook)
  }
  token = paste0("XTABLE_RAW_", basename(tempfile()), "_END")
  pending[[token]] = as.character(output)
  cat("\n", token, "\n", sep = "")
  invisible(NULL)
}

#' @rdname render
#' @export
as.character.xtra_table_rendered = function(x, ...) {
  if (x$format == "docx") {
    stop("Word tables are not text. Use render_docx() for a flextable or write_xtra_table() to save a document.", call. = FALSE)
  }
  as.character(x$value)
}

#' @rdname render
knit_print.xtra_table = function(x, ..., format = NULL) {
  knitr::knit_print(render(x, format = format), ...)
}

#' @rdname render
knit_print.xtra_table_rendered = function(x, ...) {
  if (x$format == "docx") {
    knitr::knit_print(x$value, ...)
  } else {
    knitr::asis_output(as.character(x$value))
  }
}
