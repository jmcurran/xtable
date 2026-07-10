\name{xtra-table-internal}
\alias{.xtraValidateObject}
\alias{.xtraResolveLatexAlignment}
\alias{.xtraFormatLatexCells}
\alias{.xtraFormatLatexValue}
\alias{.xtraEscapeLatex}
\alias{.xtraResolveHtmlAlignment}
\alias{.xtraFormatHtmlCells}
\alias{.xtraFormatHtmlValue}
\alias{.xtraEscapeHtml}
\title{Internal xtra table helpers}
\usage{
.xtraValidateObject(x)

.xtraResolveLatexAlignment(x)

.xtraFormatLatexCells(x)

.xtraFormatLatexValue(value, display, digits)

.xtraEscapeLatex(x)

.xtraResolveHtmlAlignment(x)

.xtraFormatHtmlCells(x)

.xtraFormatHtmlValue(value, display, digits)

.xtraEscapeHtml(x)
}
\arguments{
  \item{x}{An object or character vector, as documented for the individual
  helper.}
  \item{value}{A single non-missing source value.}
  \item{display}{A validated renderer-independent display category.}
  \item{digits}{A validated non-negative integer.}
}
\value{
The validated object, resolved alignment codes, formatted cell values, or
escaped character values, depending on the helper.
}
\description{
Internal helpers validate \code{xtra_table} invariants and support the initial
side-effect-free LaTeX and HTML renderers.
}
\keyword{internal}
