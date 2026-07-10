\name{format_digits}
\alias{format_digits}
\title{Set xtra table digits}
\usage{
format_digits(x, digits)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{digits}{\code{NULL}, a non-negative integer vector containing one value per data column (with a single value recycled), or a non-negative integer matrix with the same dimensions as the table data.}
}
\value{
A modified \code{xtra_table} object. The input object is not modified in place.
}
\description{
Sets renderer-independent digit instructions for table cells of an \code{xtra_table} object.
}
