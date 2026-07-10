\name{xtra_table}
\alias{xtra_table}
\title{Construct an xtra table}
\usage{
xtra_table(x)
}
\arguments{
  \item{x}{A data frame containing the values to be represented as a table.}
}
\value{
An object of class \code{xtra_table}. The object contains the components
\code{data}, \code{table}, \code{format}, and \code{renderers}. The source data
are preserved without rendering or coercion.
}
\description{
Creates an \code{xtra_table} object from a data frame. The object stores the
source data together with renderer-independent table state, formatting state,
and separate placeholders for LaTeX and HTML renderer configuration.
}
\details{
This constructor is part of the parallel \code{xtra_table} API. It does not
alter or replace the existing \code{xtable()} constructor or
\code{print.xtable()} method.

The initial object has the following defaults:
\itemize{
  \item no caption or label;
  \item row and column names included;
  \item no explicit alignment, digits, or display formats;
  \item an empty string for missing values; and
  \item empty LaTeX and HTML renderer settings.
}

Matrices, model objects, and other rectangular objects are deliberately not
accepted by this first constructor. Support for additional source classes may
be added after the base object model has stabilised.
}
\examples{
data = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, 0.75)
)

table = xtra_table(data)
class(table)
names(table)
}
