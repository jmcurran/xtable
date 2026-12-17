\name{add_heading_row}
\alias{add_heading_row}
\title{Add a structured heading row}
\usage{add_heading_row(x, labels, spans, position = c("before", "after"))}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{labels}{Character labels for the heading cells.}
\item{spans}{Positive integer column spans whose sum equals the number of displayed columns.}
\item{position}{Either \code{"before"} or \code{"after"}, relative to the ordinary column-name row.}
}
\value{A modified \code{xtra_table} object.}
\description{Adds a renderer-independent heading row made from labelled cells and column spans.}
\examples{
table = xtra_table(matrix(1:4, nrow = 2)) |>
  add_heading_row(c("", "Measurements"), c(1, 2), "before")
cat(render_html(table))
}
