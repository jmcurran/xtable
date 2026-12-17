\name{render_table}
\alias{render_table}
\alias{print_xtra_table}
\alias{write_xtra_table}
\title{Render, print, or write an xtra table}
\usage{
render_table(x, format = c("latex", "html", "docx"), ...)

print_xtra_table(x, format = NULL, printResults = TRUE, ...)

write_xtra_table(x, file, format = NULL, append = FALSE, ...)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{format}{\code{"latex"}, \code{"html"}, or \code{"docx"}.
For printing and writing, \code{NULL} selects automatically as in \code{render()}.}
\item{...}{Arguments passed to the selected backend.}
\item{printResults}{Whether \code{print_xtra_table()} writes to standard output.}
\item{file}{A file path.}
\item{append}{Whether to append to an existing text file. Word output cannot be appended.}
}
\value{\code{render_table()} and \code{print_xtra_table()} return the backend
value (classed text or a \code{flextable}), invisibly for \code{print_xtra_table()}.
\code{write_xtra_table()} returns the normalised file path invisibly.}
\description{Convenience operations that keep output side effects separate from the pure renderers.}
\details{Prefer \code{render()} for the common rendered-result interface.
\code{write_xtra_table()} writes HTML/LaTeX text or saves an editable Word
document using \code{flextable::save_as_docx()}.}
\examples{
table = xtra_table(data.frame(x = 1:2))
output = print_xtra_table(table, printResults = FALSE)
tempfile = tempfile(fileext = ".tex")
write_xtra_table(table, tempfile)
}
