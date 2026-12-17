\name{set_latex_sanitizers}
\alias{set_latex_sanitizers}
\alias{set_latex_math_style_exponents}
\title{Configure LaTeX sanitisation and exponent formatting}
\usage{
set_latex_sanitizers(
  x,
  text = .xtraEscapeLatex,
  rowNames = .xtraEscapeLatex,
  columnNames = .xtraEscapeLatex
)

set_latex_math_style_exponents(
  x,
  style = c("off", "inline", "ensuremath", "UTF-8")
)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{text}{A function used for ordinary cell text and metadata.}
\item{rowNames}{A function used for row names.}
\item{columnNames}{A function used for column names.}
\item{style}{One of \code{"off"}, \code{"inline"}, \code{"ensuremath"}, or \code{"UTF-8"}; or a single logical value. \code{TRUE} selects inline math and \code{FALSE} disables conversion.}
}
\value{A modified \code{xtra_table} object.}
\description{
Sets explicit LaTeX sanitisation functions and math-style exponent formatting.
Using \code{identity} deliberately opts the selected scope into raw LaTeX markup.
}
\examples{
table = xtra_table(data.frame(value = "Value_is $10^{-2}$"))
table = set_latex_sanitizers(table, text = identity)
}
