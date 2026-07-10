\name{set_missing_value}
\alias{set_missing_value}
\title{Set the xtra table missing-value representation}
\usage{
set_missing_value(x, missingValue)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{missingValue}{A single non-missing character value.}
}
\value{
A modified \code{xtra_table} object. The input object is not modified in place.
}
\description{
Sets the renderer-independent character value used to represent missing data in an \code{xtra_table} object.
}
