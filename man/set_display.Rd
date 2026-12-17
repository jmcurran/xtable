\name{set_display}
\alias{set_display}
\title{Set xtra table display formats}
\usage{
set_display(x, display)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{display}{Missing for automatic inference; \code{NULL} to clear the setting; or a character specification. Full names are \code{"string"}, \code{"integer"}, \code{"fixed"}, \code{"exponential"}, and \code{"general"}; compact codes are \code{s}, \code{d}, \code{f}, \code{e}, and \code{g}. A scalar is recycled; a full string or repetition such as \code{"*{6}{f}"} must expand to one value per data column.}
}
\value{A modified \code{xtra_table} object.}
\description{Stores renderer-independent display instructions. With no display argument, uses the historical \code{xdisplay()} inference rules.}
