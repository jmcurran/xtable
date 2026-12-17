\name{as_latex}
\alias{as_latex}
\title{Return xtra table LaTeX with a Latex class}
\usage{as_latex(x)}
\arguments{\item{x}{An \code{xtra_table} object.}}
\value{A character value of class \code{"Latex"}.}
\description{Renders an xtra table and adds the compatibility class used by \code{toLatex()}.}
\examples{
result = as_latex(xtra_table(data.frame(x = 1:2)))
class(result)
}
