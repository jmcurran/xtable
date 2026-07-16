\name{xtra-table-internal}
\alias{.xtraRectangularData}
\alias{.xtraTableData}
\alias{.xtraTimeSeriesData}
\alias{.xtraValidateObject}
\alias{.xtraApplyMathStyleExponents}
\alias{.xtraResolveLatexConfiguration}
\alias{.xtraResolveAlignment}
\alias{.xtraResolveLatexAlignment}
\alias{.xtraFormatCells}
\alias{.xtraFormatValue}
\alias{.xtraFormatLatexCells}
\alias{.xtraEscapeLatex}
\alias{.xtraResolveHtmlAlignment}
\alias{.xtraFormatHtmlCells}
\alias{.xtraEscapeHtml}
\alias{.xtraSourceSpecification}
\alias{.xtraAnovaSpecification}
\alias{.xtraAovListSpecification}
\alias{.xtraCoefficientSpecification}
\alias{.xtraPrcompSpecification}
\title{Internal xtra table helpers}
\usage{
.xtraRectangularData(x)

.xtraTableData(x)

.xtraTimeSeriesData(x)

.xtraValidateObject(x)

.xtraApplyMathStyleExponents(x, style, sanitizer = .xtraEscapeLatex)

.xtraResolveLatexConfiguration(x)

.xtraResolveAlignment(x)

.xtraResolveLatexAlignment(x)

.xtraFormatLatexCells(x, config = .xtraResolveLatexConfiguration(x))

.xtraFormatCells(x)

.xtraFormatValue(value, display, digits)

.xtraEscapeLatex(x)

.xtraResolveHtmlAlignment(x)

.xtraFormatHtmlCells(x)


.xtraEscapeHtml(x)
}
\arguments{
  \item{x}{A source object, validated \code{xtra_table}, or character vector,
  as documented for the individual helper.}
  \item{config}{A resolved LaTeX renderer configuration list.}
  \item{style}{A validated math-style exponent setting.}
  \item{sanitizer}{A function used to sanitise ordinary text.}
  \item{value}{A single non-missing source value.}
  \item{display}{A validated renderer-independent display category.}
  \item{digits}{A validated non-negative integer.}
}
\value{
A canonical data frame, the validated object, resolved semantic alignment or renderer codes,
formatted cell values, or escaped character values, depending on the helper.
}
\description{
Internal helpers convert supported rectangular sources, validate
\code{xtra_table} invariants, and support the side-effect-free LaTeX and HTML
renderers.
}
\keyword{internal}
