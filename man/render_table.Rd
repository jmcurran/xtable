\name{render_table}
\alias{render_table}
\alias{print_xtra_table}
\alias{write_xtra_table}
\title{Render, print, or write an xtra table}
\usage{
render_table(x, format = c("latex", "html"))

print_xtra_table(x, format = c("latex", "html"), printResults = TRUE)

write_xtra_table(x, file, format = c("latex", "html"), append = FALSE)
}
\arguments{
\item{x}{An \code{xtra_table} object.}
\item{format}{Either \code{"latex"} or \code{"html"}.}
\item{printResults}{Whether \code{print_xtra_table()} writes to standard output.}
\item{file}{A file path.}
\item{append}{Whether to append to an existing file.}
}
\value{\code{render_table()} and \code{print_xtra_table()} return the rendered character value, invisibly for \code{print_xtra_table()}. \code{write_xtra_table()} returns the normalised file path invisibly.}
\description{Convenience operations that keep output side effects separate from the pure renderers.}
\examples{
table = xtra_table(data.frame(x = 1:2))
output = print_xtra_table(table, printResults = FALSE)
tempfile = tempfile(fileext = ".tex")
write_xtra_table(table, tempfile)
}
