\name{set_label}
\alias{set_label}
\title{Set an xtra table label}
\usage{
set_label(x, label)
}
\arguments{
\item{x}{An \code{xtra_table} object.}

\item{label}{A single non-missing character value, or \code{NULL} to remove
the label.}
}
\value{
A modified \code{xtra_table} object. The input object is not modified in
place.
}
\description{
Sets renderer-independent label metadata on an \code{xtra_table} object.
The label is stored as table state and is not interpreted as LaTeX, HTML, or
another renderer-specific identifier by this function.
}
\examples{
data = data.frame(term = c("Intercept", "Slope"))

table = xtra_table(data) |>
  set_label("regression-results")

table$table$label
}
