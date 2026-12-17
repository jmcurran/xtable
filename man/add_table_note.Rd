\name{add_table_note}
\alias{add_table_note}
\title{Add a table-level note}
\usage{
add_table_note(x, text, marker = NULL, position = c("below", "above"))
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{text}{A single non-missing, non-empty character value.}
\item{marker}{An optional single non-missing, non-empty character value displayed before the note text.}
\item{position}{Whether the note is rendered below or above the table.}
}
\value{
A modified \code{xtra_table} object. The input object is not modified in place.
}
\description{
Appends a renderer-independent note above or below an \code{xtra_table}. Notes are stored semantically and are rendered safely by both the LaTeX and HTML renderers. Multiple notes at each position retain their insertion order.
}
\examples{
data = data.frame(term = c("Intercept", "Slope"))

table = xtra_table(data) |>
  add_table_note("Regression estimates", position = "above") |>
  add_table_note("Standard errors are shown in parentheses.") |>
  add_table_note("Results are preliminary.", marker = "*")

table$table$notes
}
