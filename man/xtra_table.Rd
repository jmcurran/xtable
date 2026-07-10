\name{xtra_table}
\alias{xtra_table}
\title{Construct an xtra table}
\usage{
xtra_table(x)
}
\arguments{
  \item{x}{A data frame, matrix, one- or two-dimensional \code{table}, or
  \code{ts} object containing values to be represented as a table.}
}
\value{
An object of class \code{xtra_table}. The object contains the components
\code{data}, \code{table}, \code{format}, and \code{renderers}. The
\code{data} component is the canonical data-frame representation of the
supplied source.
}
\description{
Creates an \code{xtra_table} object from a rectangular source. Data frames,
matrices, one- and two-dimensional tables, and time-series objects are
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

The initial object has the following defaults:
\itemize{
  \item no caption or label;
  \item row and column names included;
  \item no explicit alignment, digits, or display formats;
  \item an empty string for missing values; and
  \item empty LaTeX and HTML renderer settings.
}

Model objects, flat tables, arrays without a supported rectangular adapter,
and tables of more than two dimensions remain outside this constructor.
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
