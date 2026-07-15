\name{set_html_column_specification}
\alias{set_html_column_specification}
\title{Set an HTML column specification}
\usage{
set_html_column_specification(x, specification = NULL)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{specification}{\code{NULL}, or one specification containing one \code{l}, \code{c}, or \code{r} alignment letter per data column and optional vertical bars.}
}
\value{A modified \code{xtra_table} object.}
\description{Interprets the portable alignment-and-rule subset of LaTeX tabular column specifications for HTML output.}
\examples{
table = xtra_table(data.frame(a = 1, b = 2, c = 3)) |>
  set_html_column_specification("l|c|r")
render_html(table)
}
