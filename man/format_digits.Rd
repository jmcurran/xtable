\name{format_digits}
\alias{format_digits}
\title{Set xtra table digits}
\usage{
format_digits(x, digits)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{digits}{\code{NULL}, or a non-negative integer vector containing one value per data column. A single value is recycled across all data columns.}
}
\value{
A modified \code{xtra_table} object. The input object is not modified in place.
}
\description{
Sets renderer-independent digit instructions for the data columns of an \code{xtra_table} object.
}
