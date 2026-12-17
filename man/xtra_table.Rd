\name{xtra_table}
\alias{xtra_table}
\title{Construct an xtra table}
\usage{
xtra_table(
  x,
  ftableMethod = c("non.compact", "row.compact", "col.compact", "compact"),
  ftableSeparator = " $\\\\vert$ "
)
}
\arguments{
  \item{x}{A supported rectangular source, flat table, or statistical object.}
  \item{ftableMethod}{Layout method used when \code{x} is an \code{ftable}.}
  \item{ftableSeparator}{Separator used by compact flat-table layouts.}
}
\value{
An object of class \code{xtra_table}. The object contains the components
\code{data}, \code{table}, \code{format}, and \code{renderers}. The
\code{data} component is the canonical data-frame representation of the
supplied source.
}
\description{
Creates an \code{xtra_table} object from a supported rectangular or
statistical source. Rectangular sources and selected model objects are
converted to the canonical data-frame representation used by the renderers.
}
\details{
This constructor is part of the parallel \code{xtra_table} API. It does not
alter or replace the existing \code{xtable()} constructor or
\code{print.xtable()} method.

Data frames are preserved directly. Matrices preserve their row and column
names while being converted with \code{check.names = FALSE}. One- and
two-dimensional tables preserve their displayed row and column labels.
Time-series objects use the same rectangular layout rules as the established
\code{xtable.ts()} method, including period labels and padding incomplete
univariate periods with missing values.

\code{zoo} series preserve one row per observation and use the original index
as row names, without inserting missing periods. Univariate series have one
\code{Value} column; multivariate series retain their column names.
\code{coxph} objects provide coefficients, hazard ratios, standard errors,
z statistics, and p values. An existing \code{xtable} is converted using
\code{as.xtra_table()} to retain its supported formatting.

The initial object has the following defaults:
\itemize{
  \item no caption, label, or table notes;
  \item row and column names included;
  \item no explicit alignment, digits, or display formats;
  \item an empty string for missing values; and
  \item empty LaTeX and HTML renderer settings.
}

Flat tables use the base \code{format.ftable()} layout. Arrays without a supported rectangular adapter and tables of more than two dimensions remain outside this constructor.
}
\examples{
data = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, 0.75)
)

table = xtra_table(data)
class(table)
names(table)

matrixTable = xtra_table(matrix(1:4, nrow = 2))
matrixTable$data
}
