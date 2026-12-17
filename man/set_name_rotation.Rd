\name{set_name_rotation}
\alias{set_name_rotation}
\title{Rotate displayed row and column names}
\usage{set_name_rotation(x, rowNames = FALSE, columnNames = FALSE)}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{rowNames}{Whether displayed row names are rotated.}
\item{columnNames}{Whether displayed column names are rotated.}
}
\value{A modified \code{xtra_table} object.}
\description{Stores renderer-independent rotation state for displayed row and column names.}
\examples{
table = xtra_table(data.frame(value = 1:2)) |>
  set_name_rotation(rowNames = TRUE, columnNames = TRUE)
cat(render_latex(table))
}
