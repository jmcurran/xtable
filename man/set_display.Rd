\name{set_display}
\alias{set_display}
\title{Set xtra table display formats}
\usage{
set_display(x, display)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{display}{\code{NULL}, or a character vector containing one value per data column. Permitted values are \code{"string"}, \code{"integer"}, \code{"fixed"}, \code{"exponential"}, and \code{"general"}. A single value is recycled across all data columns.}
}
\value{
A modified \code{xtra_table} object. The input object is not modified in place.
}
\description{
Sets renderer-independent display-format instructions for the data columns of an \code{xtra_table} object.
}
