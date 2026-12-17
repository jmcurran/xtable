\name{set_caption}
\alias{set_caption}
\title{Set an xtra table caption}
\usage{
set_caption(x, caption)
}
\arguments{
\item{x}{An \code{xtra_table} object.}

\item{caption}{A single non-missing character value, or \code{NULL} to
remove the caption.}
}
\value{
A modified \code{xtra_table} object. The input object is not modified in
place.
}
\description{
Sets renderer-independent caption metadata on an \code{xtra_table} object.
The caption is stored as table state and is not rendered by this function.
}
\examples{
data = data.frame(term = c("Intercept", "Slope"))

table = xtra_table(data) |>
  set_caption("Regression results")

table$table$caption
}
