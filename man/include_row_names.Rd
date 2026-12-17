\name{include_row_names}
\alias{include_row_names}
\alias{omit_row_names}
\title{Include or omit xtra table row names}
\usage{
include_row_names(x, include = TRUE)

omit_row_names(x)
}
\arguments{
\item{x}{An \code{xtra_table} object.}

\item{include}{A single non-missing logical value. \code{TRUE} includes row
names and \code{FALSE} omits them.}
}
\value{
A modified \code{xtra_table} object. The input object is not modified in place.
}
\description{
Controls whether row names are included when an \code{xtra_table} object is
rendered. The setting is renderer-independent and is honoured by both the
LaTeX and HTML renderers.
}
\details{
\code{omit_row_names(x)} is a convenience wrapper equivalent to
\code{include_row_names(x, FALSE)}.
}
\examples{
data = data.frame(value = c(1.25, 0.75), row.names = c("A", "B"))

table = xtra_table(data) |>
  include_row_names(FALSE)

table$table$includeRowNames

table = table |>
  include_row_names()

table$table$includeRowNames
}
