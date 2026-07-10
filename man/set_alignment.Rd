\name{set_alignment}
\alias{set_alignment}
\title{Set xtra table column alignment}
\usage{
set_alignment(x, alignment)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{alignment}{\code{NULL}, or a character vector containing one value per data column. Permitted values are \code{"left"}, \code{"center"}, and \code{"right"}. A single value is recycled across all data columns.}
}
\value{
A modified \code{xtra_table} object. The input object is not modified in place.
}
\description{
Sets renderer-independent alignment instructions for the data columns of an \code{xtra_table} object.
}
