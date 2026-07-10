\name{xtra-table-internal}
\alias{.xtraValidateObject}
\title{Internal xtra table helpers}
\usage{
.xtraValidateObject(x)
}
\arguments{
\item{x}{An object to validate.}
}
\value{
\code{x}, invisibly, when the object is valid. Otherwise an error is raised.
}
\description{
Checks the internal invariants currently established for an
\code{xtra_table} object. This helper is used by configuration verbs before
modifying table state.
}
\keyword{internal}
