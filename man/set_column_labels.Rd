\name{set_column_labels}
\alias{set_column_labels}
\title{Set xtra table column display labels}
\usage{
set_column_labels(x, labels)
}
\arguments{
\item{x}{An \code{xtra_table} object.}

\item{labels}{\code{NULL} to restore the source names, an unnamed character
vector with one label per data column, or a fully named character vector
containing exact source-column names and their replacement labels.}
}
\value{
A modified \code{xtra_table} object. The input object and its source column
names are not modified in place.
}
\description{
Sets renderer-independent labels for the ordinary column-heading row without
changing the source column names stored in the table data. Complete unnamed
vectors replace every displayed label. Fully named vectors replace only the
exactly matching source columns.
}
\details{
Named replacements are matched exactly against \code{names(x$data)}. Partial
matching, case conversion, and syntactic-name conversion are not performed.
Complete inline mathematical fragments delimited by \code{$...$} or
\code{\\(...\\)} are preserved by both renderers. Other labels are escaped as
ordinary text by the selected renderer.
}
\examples{
data = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, 0.75),
  check.names = FALSE
)

table = xtra_table(data) |>
  set_column_labels(c(
    term = "Model term",
    estimate = "$\\\\hat{\\\\beta}$"
  ))

names(table$data)
table$table$columnLabels
}
