\name{include_column_names}
\alias{include_column_names}
\alias{include_col_names}
\alias{omit_column_names}
\alias{omit_col_names}
\title{Include or omit xtra table column names}
\usage{
include_column_names(x, include = TRUE)

include_col_names(x, include = TRUE)

omit_column_names(x)

omit_col_names(x)
}
\arguments{
\item{x}{An \code{xtra_table} object.}

\item{include}{A single non-missing logical value. \code{TRUE} includes column
names and \code{FALSE} omits them.}
}
\value{
A modified \code{xtra_table} object. The input object is not modified in place.
}
\description{
Controls whether column names are included when an \code{xtra_table} object is
rendered. The setting is renderer-independent and is honoured by both the
LaTeX and HTML renderers.
}
\details{
\code{include_col_names()} is a shorter alias for
\code{include_column_names()}. \code{omit_column_names(x)} and
\code{omit_col_names(x)} are convenience forms equivalent to
\code{include_column_names(x, FALSE)}.
}
\examples{
data = data.frame(term = c("Intercept", "Slope"))

table = xtra_table(data) |>
  include_col_names(FALSE)

table$table$includeColumnNames

table = table |>
  include_column_names()

table$table$includeColumnNames
}
