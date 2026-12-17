\name{set_alignment}
\alias{set_alignment}
\title{Set xtra table column alignment}
\usage{
set_alignment(x, alignment)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{alignment}{Missing for automatic inference; \code{NULL} to clear the setting; or a character specification. Full names are \code{"left"}, \code{"center"}, and \code{"right"}. Compact codes are \code{l}, \code{c}, and \code{r}. A scalar is recycled; a full string or a repetition such as \code{"*{6}{r}"} must expand to one value per data column.}
}
\value{A modified \code{xtra_table} object.}
\description{Stores renderer-independent alignment instructions. With no alignment argument, uses the historical \code{xalign()} inference rules.}
