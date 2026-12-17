\name{format_digits}
\alias{format_digits}
\title{Set xtra table digits}
\usage{
format_digits(x, digits)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{digits}{Missing for automatic inference; \code{NULL} to clear the setting; a non-negative integer vector of length one or the number of data columns; when row names are included, an xtable-compatible vector may contain one additional leading zero for the row-name column; or a non-negative integer matrix matching the data. A scalar is recycled.}
}
\value{A modified \code{xtra_table} object.}
\description{Stores renderer-independent digit instructions. With no digits argument, uses the historical \code{xdigits()} inference rules.}
